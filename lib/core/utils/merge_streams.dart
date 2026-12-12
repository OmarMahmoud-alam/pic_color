/// One stream of every event from [streams]; cancelling it cancels them all.
Stream<void> mergeStreams(List<Stream<void>> streams) => Stream<void>.multi((
  controller,
) {
  final subscriptions = [
    for (final stream in streams) stream.listen(controller.add),
  ];
  controller.onCancel = () =>
      Future.wait(subscriptions.map((subscription) => subscription.cancel()));
});
