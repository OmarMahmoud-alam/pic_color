// Scaffolds a complete feature following the project architecture.
//
//   dart run tool/create_feature.dart <feature_name> [--group <group>]
//   dart run tool/create_feature.dart products
//   dart run tool/create_feature.dart edit_profile --group profile
//
// Creates lib/features/[<group>/]<feature_name>/ with every layer (domain,
// data, di, router, presentation) plus the ARB keys, then prints the two
// registration lines to add in service_locator.dart and app_router.dart.
// Never overwrites an existing file.
import 'dart:convert';
import 'dart:io';

void main(List<String> args) {
  if (args.isEmpty || args.first.startsWith('-')) {
    stderr.writeln(
      'usage: dart run tool/create_feature.dart <snake_name> '
      '[--group <group>] [--no-remote] [--local] [--paged]',
    );
    exit(64);
  }
  final snake = args.first;
  if (!RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(snake)) {
    stderr.writeln('feature name must be snake_case: $snake');
    exit(64);
  }
  final groupIndex = args.indexOf('--group');
  final group = groupIndex >= 0 && groupIndex + 1 < args.length
      ? args[groupIndex + 1]
      : null;
  final withRemote = !args.contains('--no-remote');
  final withLocal = args.contains('--local');
  final paged = args.contains('--paged');

  final package = _packageName();
  final pascal = _pascal(snake);
  final camel = _camel(snake);
  final featurePath = group == null ? snake : '$group/$snake';
  final root = 'lib/features/$featurePath';
  final imp = 'package:$package/features/$featurePath';
  // What the read returns: one model, or one page of models.
  final result = paged
      ? 'PagedResponse<${pascal}Response>'
      : '${pascal}Response';
  final pagedImport = paged
      ? "import 'package:$package/core/common/pagination/pagination.dart';\n"
      : '';

  if (Directory(root).existsSync()) {
    stderr.writeln('$root already exists — refusing to overwrite.');
    exit(1);
  }

  final files = <String, String>{
    // ---- data: models -----------------------------------------------------
    '$root/data/models/requests/get_${snake}_request.dart': paged
        ? '''
import 'package:$package/core/common/pagination/pagination.dart';

class Get${pascal}Request with PagedRequest {
  const Get${pascal}Request({this.page = 1, this.search});

  @override
  final int page;
  final String? search;

  Map<String, dynamic> toJson() => {
    ...pagingJson,
    if (search != null && search!.isNotEmpty) 'search': search,
  };
}
'''
        : '''
/// Empty today; filters are added here so the abstract never changes.
class Get${pascal}Request {
  const Get${pascal}Request();

  Map<String, dynamic> toJson() => const {};
}
''',
    '$root/data/models/responses/${snake}_response.dart':
        '''
class ${pascal}Response {
  final int id;
  final String name;

  const ${pascal}Response({required this.id, required this.name});

  factory ${pascal}Response.fromJson(Map<String, dynamic> json) {
    return ${pascal}Response(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
    );
  }
}
''',
    // ---- data: data sources ----------------------------------------------
    if (withRemote)
      '$root/data/data_sources/${snake}_remote_data_source.dart':
          '''
${pagedImport}import '$imp/data/models/requests/get_${snake}_request.dart';
import '$imp/data/models/responses/${snake}_response.dart';

abstract class ${pascal}RemoteDataSource {
  Future<$result> get$pascal(Get${pascal}Request request);
}
''',
    if (withRemote)
      '$root/data/data_sources/${snake}_remote_data_source_impl.dart':
          '''
${pagedImport}import 'package:$package/core/network/api_constants.dart';
import 'package:$package/core/network/api_consumer.dart';
import '$imp/data/models/requests/get_${snake}_request.dart';
import '$imp/data/models/responses/${snake}_response.dart';
import '${snake}_remote_data_source.dart';

class ${pascal}RemoteDataSourceImpl implements ${pascal}RemoteDataSource {
  ${pascal}RemoteDataSourceImpl(this._apiConsumer);

  final ApiConsumer _apiConsumer;

  @override
  Future<$result> get$pascal(Get${pascal}Request request) {
    return _apiConsumer.get(
      ApiConstants.$camel,
      queryParameters: request.toJson(),
      parser: (data) => ${paged ? 'PagedResponse.fromJson(\n        data as Map<String, dynamic>,\n        ${pascal}Response.fromJson,\n      )' : '${pascal}Response.fromJson(data as Map<String, dynamic>)'},
    );
  }
}
''',
    if (withLocal)
      '$root/data/data_sources/${snake}_local_data_source.dart':
          '''
abstract class ${pascal}LocalDataSource {
  List<Map<String, dynamic>> readCached();
  Future<void> writeCached(List<Map<String, dynamic>> value);
}
''',
    if (withLocal)
      '$root/data/data_sources/${snake}_local_data_source_impl.dart':
          '''
import 'package:$package/core/cache/local_storage.dart';
import '${snake}_local_data_source.dart';

class ${pascal}LocalDataSourceImpl implements ${pascal}LocalDataSource {
  ${pascal}LocalDataSourceImpl(this._storage);

  static const String _key = '${snake}_cache';
  final LocalStorage _storage;

  @override
  List<Map<String, dynamic>> readCached() => _storage.readJsonList(_key);

  @override
  Future<void> writeCached(List<Map<String, dynamic>> value) =>
      _storage.writeJsonList(_key, value);
}
''',
    // ---- domain -----------------------------------------------------------
    '$root/domain/repositories/${snake}_repository.dart':
        '''
${pagedImport}import 'package:$package/core/network/api_result.dart';
import '$imp/data/models/requests/get_${snake}_request.dart';
import '$imp/data/models/responses/${snake}_response.dart';

abstract class ${pascal}Repository {
  Future<ApiResult<$result>> get$pascal(Get${pascal}Request request);
}
''',
    // ---- data: repository -------------------------------------------------
    '$root/data/repositories/${snake}_repository_impl.dart':
        '''
${pagedImport}import 'package:$package/core/error/error_handler.dart';
import 'package:$package/core/network/api_result.dart';
${withRemote ? "import '$imp/data/data_sources/${snake}_remote_data_source.dart';\n" : ''}${withLocal ? "import '$imp/data/data_sources/${snake}_local_data_source.dart';\n" : ''}import '$imp/data/models/requests/get_${snake}_request.dart';
import '$imp/data/models/responses/${snake}_response.dart';
import '$imp/domain/repositories/${snake}_repository.dart';

class ${pascal}RepositoryImpl implements ${pascal}Repository {
  ${pascal}RepositoryImpl(${withRemote ? 'this._remoteDataSource' : ''}${withRemote && withLocal ? ', ' : ''}${withLocal ? 'this._localDataSource' : ''});
${withRemote ? '\n  final ${pascal}RemoteDataSource _remoteDataSource;' : ''}${withLocal ? '\n  final ${pascal}LocalDataSource _localDataSource;' : ''}

  @override
  Future<ApiResult<$result>> get$pascal(Get${pascal}Request request) =>
${withRemote
            ? '      ErrorHandler.guard(() => _remoteDataSource.get$pascal(request));'
            : paged
            ? "      ErrorHandler.guard(() async {\n        final cached = _localDataSource.readCached();\n        return PagedResponse.single(cached.map(${pascal}Response.fromJson).toList());\n      });"
            : "      ErrorHandler.guard(() async {\n        final cached = _localDataSource.readCached();\n        return ${pascal}Response.fromJson(cached.isEmpty ? const <String, dynamic>{} : cached.first);\n      });"}
}
''',
    // ---- di ---------------------------------------------------------------
    '$root/di/${snake}_di.dart':
        '''
import 'package:$package/core/locator/service_locator.dart';
${withRemote ? "import '$imp/data/data_sources/${snake}_remote_data_source.dart';\nimport '$imp/data/data_sources/${snake}_remote_data_source_impl.dart';\n" : ''}${withLocal ? "import '$imp/data/data_sources/${snake}_local_data_source.dart';\nimport '$imp/data/data_sources/${snake}_local_data_source_impl.dart';\n" : ''}import '$imp/data/repositories/${snake}_repository_impl.dart';
import '$imp/domain/repositories/${snake}_repository.dart';

class ${pascal}DI {
  const ${pascal}DI._();

  static void setup() {
${withRemote ? '    sl.registerLazySingleton<${pascal}RemoteDataSource>(\n      () => ${pascal}RemoteDataSourceImpl(sl()),\n    );\n' : ''}${withLocal ? '    sl.registerLazySingleton<${pascal}LocalDataSource>(\n      () => ${pascal}LocalDataSourceImpl(sl()),\n    );\n' : ''}    sl.registerLazySingleton<${pascal}Repository>(
      () => ${pascal}RepositoryImpl(${withRemote ? 'sl()' : ''}${withRemote && withLocal ? ', ' : ''}${withLocal ? 'sl()' : ''}),
    );
  }
}
''',
    // ---- router -----------------------------------------------------------
    '$root/router/${snake}_names.dart':
        '''
class ${pascal}RouterNames {
  const ${pascal}RouterNames._();

  static const String path = '/${snake.replaceAll('_', '-')}';
}
''',
    '$root/router/${snake}_router.dart':
        '''
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:$package/core/Router/app_page_transitions.dart';
import 'package:$package/core/locator/service_locator.dart';
import '$imp/presentation/cubit/${snake}_cubit.dart';
import '$imp/presentation/views/${snake}_view.dart';
import '${snake}_names.dart';

class ${pascal}Router {
  const ${pascal}Router._();

  static List<RouteBase> get routes => [
    GoRoute(
      path: ${pascal}RouterNames.path,
      pageBuilder: (context, state) => AppPageTransitions.forward(
        state,
        BlocProvider(
          create: (_) => ${pascal}Cubit(sl())..${paged ? 'fetchNextPage' : 'get$pascal'}(),
          child: const ${pascal}View(),
        ),
      ),
    ),
  ];
}
''',
    // ---- presentation -----------------------------------------------------
    '$root/presentation/cubit/${snake}_cubit.dart': paged
        ? '''
import 'package:$package/core/common/pagination/pagination.dart';
import 'package:$package/core/general/safe_cubit.dart';
import '$imp/data/models/requests/get_${snake}_request.dart';
import '$imp/data/models/responses/${snake}_response.dart';
import '$imp/domain/repositories/${snake}_repository.dart';

part '${snake}_state.dart';

class ${pascal}Cubit extends SafeCubit<${pascal}State> {
  ${pascal}Cubit(this._repository) : super(${pascal}State());

  final ${pascal}Repository _repository;

  Future<void> fetchNextPage() async {
    final paging = state.$camel;
    if (paging.isLoading || !paging.hasNextPage) return;
    emit(state.copyWith($camel: paging.loading()));

    final request = Get${pascal}Request(
      page: paging.nextIntPageKey,
      search: state.search,
    );
    final result = await _repository.get$pascal(request);
    result.fold(
      onSuccess: (page) =>
          emit(state.copyWith($camel: state.$camel.appendPage(page))),
      onFailure: (failure) =>
          emit(state.copyWith($camel: state.$camel.failed(failure.message))),
    );
  }

  Future<void> refresh() {
    emit(state.copyWith($camel: state.$camel.reset()));
    return fetchNextPage();
  }

  Future<void> search(String query) {
    emit(state.copyWith(search: query, $camel: state.$camel.reset()));
    return fetchNextPage();
  }
}
'''
        : '''
import 'package:$package/core/general/request_status.dart';
import 'package:$package/core/general/safe_cubit.dart';
import '$imp/data/models/requests/get_${snake}_request.dart';
import '$imp/data/models/responses/${snake}_response.dart';
import '$imp/domain/repositories/${snake}_repository.dart';

part '${snake}_state.dart';

class ${pascal}Cubit extends SafeCubit<${pascal}State> {
  ${pascal}Cubit(this._repository) : super(const ${pascal}State());

  final ${pascal}Repository _repository;

  Future<void> get$pascal() async {
    if (state.status.isLoading) return;
    emit(state.copyWith(status: RequestStatus.loading));

    final result = await _repository.get$pascal(const Get${pascal}Request());
    result.fold(
      onSuccess: (data) =>
          emit(state.copyWith(status: RequestStatus.success, $camel: data)),
      onFailure: (failure) => emit(
        state.copyWith(
          status: RequestStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }
}
''',
    '$root/presentation/cubit/${snake}_state.dart': paged
        ? '''
part of '${snake}_cubit.dart';

class ${pascal}State {
  final AppPagingState<${pascal}Response> $camel;
  final String search;

  ${pascal}State({AppPagingState<${pascal}Response>? $camel, this.search = ''})
    : $camel = $camel ?? PagingState();

  ${pascal}State copyWith({
    AppPagingState<${pascal}Response>? $camel,
    String? search,
  }) {
    return ${pascal}State(
      $camel: $camel ?? this.$camel,
      search: search ?? this.search,
    );
  }
}
'''
        : '''
part of '${snake}_cubit.dart';

class ${pascal}State {
  final RequestStatus status;
  final ${pascal}Response? $camel;

  /// Read only when `status.isFailure`.
  final String? errorMessage;

  const ${pascal}State({
    this.status = RequestStatus.initial,
    this.$camel,
    this.errorMessage,
  });

  ${pascal}State copyWith({
    RequestStatus? status,
    ${pascal}Response? $camel,
    String? errorMessage,
  }) {
    return ${pascal}State(
      status: status ?? this.status,
      $camel: $camel ?? this.$camel,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
''',
    '$root/presentation/widgets/${snake}_item_widget.dart':
        '''
import 'package:flutter/material.dart';

import 'package:$package/core/theme/theme.dart';

class ${pascal}ItemWidget extends StatelessWidget {
  const ${pascal}ItemWidget({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 24,
        vertical: 12,
      ),
      child: Text(title, style: context.textStyles.body),
    );
  }
}
''',
    '$root/presentation/sections/${snake}_content_section.dart': paged
        ? '''
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:$package/core/common/pagination/pagination.dart';
import 'package:$package/translate/translate.dart';
import '$imp/data/models/responses/${snake}_response.dart';
import '$imp/presentation/cubit/${snake}_cubit.dart';
import '$imp/presentation/widgets/${snake}_item_widget.dart';

class ${pascal}ContentSection extends StatelessWidget {
  const ${pascal}ContentSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<${pascal}Cubit, ${pascal}State, AppPagingState<${pascal}Response>>(
      selector: (state) => state.$camel,
      builder: (context, paging) {
        final cubit = context.read<${pascal}Cubit>();
        return AppPagedListView<${pascal}Response>(
          state: paging,
          fetchNextPage: cubit.fetchNextPage,
          onRefresh: cubit.refresh,
          emptyTitle: context.tr.${camel}Title,
          itemBuilder: (context, item, index) =>
              ${pascal}ItemWidget(title: item.name),
        );
      },
    );
  }
}
'''
        : '''
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:$package/core/common/widgets/app_placeholder_kind.dart';
import 'package:$package/core/common/widgets/app_placeholder_widget.dart';
import 'package:$package/core/general/request_status.dart';
import 'package:$package/translate/translate.dart';
import '$imp/presentation/cubit/${snake}_cubit.dart';
import '$imp/presentation/widgets/${snake}_item_widget.dart';

class ${pascal}ContentSection extends StatelessWidget {
  const ${pascal}ContentSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<${pascal}Cubit, ${pascal}State>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.$camel != current.$camel,
      builder: (context, state) {
        return switch (state.status) {
          RequestStatus.initial ||
          RequestStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          RequestStatus.failure => AppPlaceholderWidget(
            kind: AppPlaceholderKind.failure,
            title: context.tr.commonErrorTitle,
            message: (state.errorMessage ?? LocaleKeys.errorsUnknown).tr(
              context,
            ),
            actionLabel: context.tr.commonRetry,
            onAction: context.read<${pascal}Cubit>().get$pascal,
          ),
          RequestStatus.success => ${pascal}ItemWidget(
            title: state.$camel?.name ?? '',
          ),
        };
      },
    );
  }
}
''',
    '$root/presentation/views/${snake}_view.dart':
        '''
import 'package:flutter/material.dart';

import 'package:$package/translate/translate.dart';
import '$imp/presentation/sections/${snake}_content_section.dart';

class ${pascal}View extends StatelessWidget {
  const ${pascal}View({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr.${camel}Title)),
      body: const SafeArea(
        child: Column(children: [Expanded(child: ${pascal}ContentSection())]),
      ),
    );
  }
}
''',
  };

  for (final entry in files.entries) {
    final file = File(entry.key)..createSync(recursive: true);
    file.writeAsStringSync(entry.value.trimLeft());
  }
  _addArbKeys(snake, camel, pascal);
  _addApiConstant(camel, snake);

  Process.runSync('dart', ['format', root]);
  stdout
    ..writeln('✔ created ${files.length} files under $root')
    ..writeln()
    ..writeln('Now register the feature (2 lines each):')
    ..writeln('  lib/core/locator/service_locator.dart')
    ..writeln("    import '$imp/di/${snake}_di.dart';")
    ..writeln('    ${pascal}DI.setup();')
    ..writeln('  lib/core/Router/app_router.dart')
    ..writeln("    import '$imp/router/${snake}_router.dart';")
    ..writeln('    ...${pascal}Router.routes,')
    ..writeln()
    ..writeln(
      'Then: flutter gen-l10n && dart run tool/generate_locale_keys.dart '
      '&& dart analyze',
    );
}

/// Adds `<camel>Title` to both .arb files (Arabic value left as TODO).
void _addArbKeys(String snake, String camel, String pascal) {
  for (final lang in ['en', 'ar']) {
    final file = File('lib/translate/l10n/app_$lang.arb');
    final map = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final key = '${camel}Title';
    if (map.containsKey(key)) continue;
    map[key] = lang == 'en' ? _title(snake) : 'TODO ${_title(snake)}';
    if (lang == 'en') map['@$key'] = {'description': 'key: $snake.title'};
    file.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(map)}\n',
    );
  }
}

void _addApiConstant(String camel, String snake) {
  final file = File('lib/core/network/api_constants.dart');
  var source = file.readAsStringSync();
  if (source.contains('static const String $camel =')) return;
  final marker = '  // Location — DISABLED';
  final line =
      "  // ${_title(snake)}\n  static const String $camel = 'api/v1/${snake.replaceAll('_', '-')}';\n\n";
  source = source.contains(marker)
      ? source.replaceFirst(marker, '$line$marker')
      : source.replaceFirst(RegExp(r'\n}\s*$'), '\n$line}\n');
  file.writeAsStringSync(source);
}

String _packageName() {
  final line = File(
    'pubspec.yaml',
  ).readAsLinesSync().firstWhere((l) => l.startsWith('name:'));
  return line.split(':')[1].trim();
}

String _pascal(String snake) =>
    snake.split('_').map((p) => p[0].toUpperCase() + p.substring(1)).join();

String _camel(String snake) {
  final pascal = _pascal(snake);
  return pascal[0].toLowerCase() + pascal.substring(1);
}

String _title(String snake) =>
    snake.split('_').map((p) => p[0].toUpperCase() + p.substring(1)).join(' ');
