# Pic Color: البيانات والعقود

> أي تغيير في الـ schema أو في عقد الـ channels لازم يتكتب هنا الأول. والكود لازم يفضل مطابق للملف ده.
> §1 النماذج · §2 قاعدة البيانات · §3 الإعدادات · §4 عقد النيتف · §5 صيغ التصدير · §6 الصلاحيات والـ Manifest · §7 السيناريوهات

## §1 النماذج

### في `core/color/` (Dart صافي، موجود من المرحلة 0)
| النوع | الحقول | ملاحظات |
|---|---|---|
| `ArgbColor` | `int value` | الحقول المشتقة: `alpha` و`red` و`green` و`blue` و`opaque`، وفيه `==` و`hashCode`. **التخزين والنقل دايماً بالـ int ده** |
| `ColorFormat` | enum: `hex`، `rgb`، `hsl`، `flutter`، `android` | `ColorFormatter.format(color, format)` و`ColorFormatter.parseHex(text)` |
| `Hsl` | `hue` (0–360)، `saturation` (0–1)، `lightness` (0–1) | `ColorSpaces.toHsl` و`fromHsl` |
| `Lab` | `l`، `a`، `b` (CIE L\*a\*b\*، D65) | `ColorSpaces.toLab` |
| `ContrastResult` | `ratio`، وAA وAAA للنص العادي والكبير، و`passesUi` (3:1) | `Contrast.between(foreground, background)` |
| `ColorDistance` | `cie76(a, b)` | CIEDE2000 هيتضاف في F19 |
| `ScreenFrame` | `width`، `height`، `densityDpi`، `Uint8List rgba` | `pixelAt(x, y)`، `downscaled(maxSide)`، `isBlank`، `toDp(px)` |
| `PaletteSwatch` | `ArgbColor color`، `double share` (0–1) | الناتج بيتنظّم من الأكبر للأصغر |
| `PaletteExtractor` | `extract(PaletteRequest)` | k-means++ ببذرة ثابتة وبيدمج الألوان اللي ΔE بينها أقل من `mergeDistance`. ينفع يتشغل جوه `Isolate.run` |

### في `core/platform/` (العقود، موجودة من المرحلة 0، والتنفيذ النيتف في المرحلة 1)
| النوع | الحقول |
|---|---|
| `OverlayStatus` | enum: `stopped`، `starting`، `running` |
| `CapturedScreen` | `ScreenFrame frame`، `String? sourcePackage`، `String? sourceLabel` |
| `UiNode` (المرحلة 4) | `left`، `top`، `right`، `bottom` (px)، `kind` (اسم الـ class المختصر)، `hasText`، `clickable`، `depth` |

### نماذج المكتبة (بتتعمل في المرحلة 2 في `core/library/`، لأن `inspector` بيكتب و`library` بيقرا)
| النوع | الحقول |
|---|---|
| `SavedColor` | `id`، `ArgbColor color`، `sourcePackage?`، `sourceLabel?`، `x?`، `y?`، `note`، `isFavorite`، `thumbnailPath?`، `createdAt` |
| `SavedPalette` | `id`، `name`، `sourcePackage?`، `sourceLabel?`، `isFavorite`، `thumbnailPath?`، `createdAt`، `List<PaletteSwatch> swatches` |
| `ColorCollection` | `id`، `name`، `sortOrder`، `createdAt`، `colorCount` |
| `HistoryEntry` | `id`، `ArgbColor color`، `sourcePackage?`، `createdAt` |

## §2 قاعدة البيانات (sqflite)
- اسم الملف `pic_color.db`، والإصدار `2` (v2 زوّدت `palettes.source_version` عشان F34).
- الكود في `core/database/database_schema.dart`، والفتح في `core/database/app_database.dart`.
- الـ engine الاتنين بيفتحوا نفس الملف. شغالين بـ `PRAGMA foreign_keys = ON` و`journal_mode = WAL`، عشان القراية والكتابة من الاتنين ما يقفلوش بعض.

```sql
CREATE TABLE colors (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  argb            INTEGER NOT NULL,
  hex             TEXT    NOT NULL,          -- 'RRGGBB' uppercase, for LIKE search
  source_package  TEXT,
  source_label    TEXT,
  x               INTEGER,
  y               INTEGER,
  note            TEXT    NOT NULL DEFAULT '',
  is_favorite     INTEGER NOT NULL DEFAULT 0,
  thumbnail_path  TEXT,
  created_at      INTEGER NOT NULL           -- epoch ms
);
CREATE INDEX idx_colors_created ON colors(created_at DESC);
CREATE INDEX idx_colors_source  ON colors(source_package);

CREATE TABLE palettes (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  name            TEXT    NOT NULL,
  source_package  TEXT,
  source_label    TEXT,
  is_favorite     INTEGER NOT NULL DEFAULT 0,  -- the palette pinned to the home widget (F29), one at a time
  thumbnail_path  TEXT,
  created_at      INTEGER NOT NULL,
  source_version  TEXT                        -- v2 (F34): the app's versionName
);

CREATE TABLE palette_swatches (
  palette_id  INTEGER NOT NULL REFERENCES palettes(id) ON DELETE CASCADE,
  position    INTEGER NOT NULL,
  argb        INTEGER NOT NULL,
  share       REAL    NOT NULL,
  PRIMARY KEY (palette_id, position)
);

CREATE TABLE collections (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  name        TEXT    NOT NULL,
  sort_order  INTEGER NOT NULL,
  created_at  INTEGER NOT NULL
);

CREATE TABLE collection_colors (
  collection_id  INTEGER NOT NULL REFERENCES collections(id) ON DELETE CASCADE,
  color_id       INTEGER NOT NULL REFERENCES colors(id)      ON DELETE CASCADE,
  added_at       INTEGER NOT NULL,
  PRIMARY KEY (collection_id, color_id)
);

CREATE TABLE history (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  argb            INTEGER NOT NULL,
  source_package  TEXT,
  created_at      INTEGER NOT NULL
);
-- Capped at 50 rows: every insert is followed by
-- DELETE FROM history WHERE id NOT IN (SELECT id FROM history ORDER BY id DESC LIMIT 50)
```

**الـ migrations:** v1 → v2: `ALTER TABLE palettes ADD COLUMN source_version TEXT` (`DatabaseSchema.upgrade`). كل إصدار جديد بيتعمله خطوة في `upgrade`، واختبار بيفتح DB بالإصدار القديم ويعمل upgrade. **ممنوع تعديل جدول موجود من غير migration.**

**الصور المصغّرة:** في `getApplicationSupportDirectory()/thumbs/<uuid>.png` (256px). لما الصف يتمسح، الملف بيتمسح معاه في نفس الـ repository.

## §3 الإعدادات (`LocalStorage`)
| المفتاح | النوع | الافتراضي | مين بيستخدمه |
|---|---|---|---|
| (اللغة) | — | `ar` | `AppLocaleController` بتاع القالب |
| `settings.colorFormat` | `ColorFormat.name` | `hex` | الـ inspector، والمكتبة |
| `settings.bubbleSize` | `small` / `medium` / `large` (48/56/64dp) | `medium` | الفقاعة |
| `settings.haptics` | bool | `true` | الـ inspector |
| `settings.paletteSize` | int من 4 لـ 12 | `8` | الباليتة |
| `settings.reopenLastMode` | bool | `true` | الفقاعة |
| `settings.shakeToCapture` | bool | `false` | الفقاعة (F32) |
| `settings.speakColor` | bool | `false` | القطّارة (F24) |
| `overlay.bubbleX`، `overlay.bubbleY` | double (نسبة 0–1 من الشاشة) | `1.0`، `0.3` | الفقاعة |
| `overlay.lastMode` | `picker` / `palette` / `pins` / `inspect` | `picker` | الفقاعة |
| `onboarding.seen` | bool | `false` | الـ splash (بيتخزن في `SecureStorage` بتاع القالب) |

> **engine-ين = نسختين من SharedPreferences في الذاكرة.** فلما الإعدادات تتغير، التطبيق الأساسي بيبعت `settingsChanged`، والـ overlay بيعمل `reload()` وبعدين يقرا من جديد.

## §4 عقد النيتف (MethodChannels)
الأسماء في `core/platform/platform_channels.dart`. وكل الأرقام بالبكسل الحقيقي لو ما اتقالش غير كده.

### `pic_color/overlay`، من التطبيق الأساسي
| الطريقة | المدخلات | الناتج | ملاحظات |
|---|---|---|---|
| `start` | — | `bool` | بتشغّل `PicColorOverlayService`. لو العرض فوق التطبيقات مقفول بترمي `PERMISSION_DENIED`. طلب التصوير **مش** هنا، بيحصل أول دوسة على الفقاعة |
| `stop` | — | `void` | |
| `status` | — | `'stopped' \| 'starting' \| 'running'` | |
| `canDrawOverlays` | — | `bool` | `Settings.canDrawOverlays` |
| `openOverlaySettings` | — | `void` | `ACTION_MANAGE_OVERLAY_PERMISSION` للـ package بتاعنا |
| `hasUsageAccess` | — | `bool` | اختياري، عشان نعرف اسم التطبيق اللي في الواجهة |
| `openUsageAccessSettings` | — | `void` | |
| `isInspectorServiceEnabled` | — | `bool` | المرحلة 4 |
| `openAccessibilitySettings` | — | `void` | المرحلة 4 |
| `notifySettingsChanged` | — | `void` | النيتف بيوصّلها للـ overlay engine |
| `shareText` | `{text:String}` | `void` | من التطبيق الأساسي: شاشة المشاركة بتاعة النظام (`ACTION_SEND`) |
| `notifyLibraryChanged` | — | `void` | من الـ overlay engine: النيتف بيبعت `libraryChanged` للتطبيق الأساسي لو مفتوح. ومن التطبيق الأساسي: بيحدّث الويدجت (F29) |
| `hasSpeechVoice` | `{language:String}` | `bool` | F24: فيه صوت TTS للغة دي شغال من غير نت؟ |
| `openSpeechSettings` | — | `void` | إعدادات تحويل النص لكلام بتاعة النظام |

**من النيتف للـ Dart** (على نفس الـ channel): `statusChanged {status}`، و`libraryChanged {}`، و`settingsChanged {}`. التلاتة بيوصلوا للـ engine الاتنين (`OverlayBridge` في `core/platform/`).

> **إذن الإشعارات مش في العقد ده.** بيتقري ويتطلب بـ `permission_handler` من خلال `NotificationPermissionService` (`core/services/`)، وتحت Android 13 بيرجع مسموح على طول. الـ Dart مش بيبعت `start` غير لما الإذنين المطلوبين يبقوا موجودين (`RequiredPermissions`).

### `pic_color/capture`، من الـ overlay engine
| الطريقة | المدخلات | الناتج |
|---|---|---|
| `capture` | — | `{width:int, height:int, densityDpi:int, rgba:Uint8List, sourcePackage:String?, sourceLabel:String?, sourceVersion:String?}` أو خطأ `PERMISSION_DENIED` (الموافقة اترفضت) / `CAPTURE_FAILED` (timeout أو IO) / `NOT_RUNNING` |
| `reportFrozenShown` | — | `void`. بتتنادى بعد أول frame للمفتّش، والـ service بتسجّل توقيت الـ gate في الـ log (`PicColorGate`) |

**ترتيب `capture` في النيتف:**
1. لو مفيش `MediaProjection`: يفتح `ProjectionPermissionActivity` الشفافة، وهي تطلب `createScreenCaptureIntent` (على API 34+ بـ `createConfigForDefaultDisplay`، يعني الشاشة كلها بس) وترجّع النتيجة للـ service. بعدها الـ service بتضيف نوع `mediaProjection` وتستنى 300ms لحد ما الـ dialog يختفي.
2. يخفي نافذة الفقاعة (alpha 0 و`NOT_TOUCHABLE`، من غير ما يشيلها).
3. يستنى frame جديد بعد وقت الإخفاء، وبعده 34ms كمان لـ frame أحدث (أقصى حاجة 400ms).
4. ينسخ `Image.planes[0]` لـ RGBA مضغوطة: بيشيل الـ `rowStride` padding، وبيبعت `width*height*4` بايت بالظبط.
5. الفقاعة بترجع مع `collapse` (الـ Dart بيعمل `expand` الأول عشان يعرض الصورة).

### `pic_color/window`، من الـ overlay engine
| الطريقة | المدخلات | ملاحظات |
|---|---|---|
| `expand` | — | النافذة تبقى ملء الشاشة وتقدر تاخد اللمس (للمفتّش) |
| `collapse` | — | ترجع لمقاس الفقاعة وتظهرها تاني |
| `moveBubble` | `{x:double, y:double}` | نسب من 0 لـ 1 من المساحة اللي الفقاعة تقدر تتحرك فيها. بتتستخدم بس لترجيع المكان المحفوظ |
| `setBubbleSize` | `{dp:int}` | |
| `copyToClipboard` | `{text:String}` | من الـ service، لأن الـ overlay مالوش activity |
| `haptic` | `{kind:'light'\|'medium'}` | |
| `openApp` | `{route:String?}` | يفتح التطبيق الأساسي على route معيّن |
| `setShakeEnabled` | `{enabled:bool}` | F32: الـ accelerometer شغال وقت ما الإعداد مفتوح بس. الهزّة (2.5g مرتين في 600ms، وبعدها 1.5 ثانية سكوت) بتعمل زي `bubbleTapped` لو المفتّش مقفول |
| `setSpeechEnabled` | `{enabled:bool}` | F24: بيجهّز `TextToSpeech` أو يقفله |
| `speak` | `{text:String, language:String}` | F24: صوت من غير نت بس (`isNetworkConnectionRequired == false`)، ولو مفيش مش بيقول حاجة. `QUEUE_FLUSH` |

**من النيتف للـ Dart** (على `pic_color/window`). السحب واللزق في الحافة نيتف، والـ Dart بيسمع بس:
| الحدث | البيانات | معناه |
|---|---|---|
| `bubbleTapped` | `{}` | لمسة أقل من الـ touch slop، فالـ Dart بيبدأ التصوير |
| `bubbleMoved` | `{x:double, y:double}` | بعد حركة اللزق، والـ Dart بيحفظ المكان (`overlay.bubbleX/Y`) |
| `stopRequested` | `{}` | الفقاعة اتسابت على ✕. الـ Dart بينضّف وبعدين يبعت `stop` على `pic_color/overlay`. لو ما ردّش في 1.5 ثانية الـ service بتقفل لوحدها |
| `configurationChanged` | `{}` | الشاشة لفّت، فالـ Dart بيقفل المفتّش لو مفتوح |

### `pic_color/inspect`، من الـ overlay engine (المرحلة 4)
| الطريقة | الناتج |
|---|---|
| `nodes` | `List<{left,top,right,bottom,kind,hasText,clickable,depth}>` للنافذة اللي في الواجهة، **من غير نصوص** |

**الأخطاء:** أي طريقة بترمي `PlatformException` بكود واحد من دول: `PERMISSION_DENIED`، `NOT_RUNNING`، `CAPTURE_FAILED`، `SERVICE_DISABLED`. وفي Dart بتتحول لـ `PlatformFailure`، ورسالتها مفتاح ترجمة.

## §5 صيغ التصدير (F15، F16)
باليتة المثال: `#1DA1F2` (primary)، و`#14171A`، و`#F5F8FA` (surface).

**Flutter (`pic_color_theme.dart`):**
```dart
import 'package:flutter/material.dart';

const picColorScheme = ColorScheme.light(
  primary: Color(0xFF1DA1F2),
  onPrimary: Color(0xFFFFFFFF),
  secondary: Color(0xFF14171A),
  onSecondary: Color(0xFFFFFFFF),
  surface: Color(0xFFF5F8FA),
  onSurface: Color(0xFF14171A),
);

final picColorTheme = ThemeData(colorScheme: picColorScheme, useMaterial3: true);
```
الـ `on*` بيتختار تلقائي: أبيض أو أسود، حسب مين فيهم تباينه أعلى (`Contrast`).

**CSS:**
```css
:root {
  --pc-primary: #1DA1F2;
  --pc-secondary: #14171A;
  --pc-surface: #F5F8FA;
}
```

**JSON:**
```json
{ "name": "Twitter", "source": "com.twitter.android", "colors": [
  { "role": "primary", "hex": "#1DA1F2", "share": 0.12 },
  { "role": "secondary", "hex": "#14171A", "share": 0.08 },
  { "role": "surface", "hex": "#F5F8FA", "share": 0.71 } ] }
```

**Tailwind:** `module.exports = { theme: { extend: { colors: { primary: '#1DA1F2', secondary: '#14171A', surface: '#F5F8FA' } } } }`

**Android `colors.xml`:** `<color name="primary">#FF1DA1F2</color>` لكل لون.

## §6 الصلاحيات والـ Manifest (بتتضاف في المرحلة 1)
| الصلاحية | ليه | إمتى بتتطلب |
|---|---|---|
| `SYSTEM_ALERT_WINDOW` | الفقاعة والمفتّش فوق التطبيقات | الـ onboarding، خطوة 1 (إجبارية) |
| `POST_NOTIFICATIONS` | إشعار الـ foreground service (Android 13+) | الـ onboarding، خطوة 2 (إجبارية) |
| `FOREGROUND_SERVICE` + `FOREGROUND_SERVICE_MEDIA_PROJECTION` | الـ service من نوع `mediaProjection` | في الـ manifest بس |
| موافقة `MediaProjection` | تصوير الشاشة | أول دوسة على الفقاعة في كل جلسة |
| `PACKAGE_USAGE_STATS` (Usage Access) | اسم التطبيق اللي اتاخد منه اللون | الـ onboarding، خطوة 4 (اختيارية) |
| ~~`BIND_ACCESSIBILITY_SERVICE`~~ | مش مستخدمة: F12 اتلغت، وF32 بالهزّة بس | — |
| `CAMERA` | وضع الكاميرا (F26) | أول ما شاشة الكاميرا تتفتح. لو اترفض: رسالة وزرار للإعدادات، ومش بيتسأل تاني لوحده |
| `<queries>` | intent `MAIN/LAUNCHER` (اسم وإصدار التطبيق، F34)، و`TTS_SERVICE` (F24) | في الـ manifest بس |
| `QUERY_ALL_PACKAGES` | **مش هنستخدمها.** اسم التطبيق بيتجاب بـ `getApplicationLabel` للـ package اللي عندنا اسمه بس | — |

```xml
<service
    android:name=".overlay.PicColorOverlayService"
    android:exported="false"
    android:foregroundServiceType="mediaProjection" />
<activity
    android:name=".capture.ProjectionPermissionActivity"
    android:theme="@android:style/Theme.Translucent.NoTitleBar"
    android:excludeFromRecents="true"
    android:exported="false" />
```

## §7 السيناريوهات
**تختار لون وتحفظه (F01 → F02 → F03 → F04):**
1. تدوس على الفقاعة، فالـ overlay يبعت `capture`.
2. النيتف يرجّع الصورة، والـ overlay يبعت `expand`.
3. القطّارة تقرا البكسل بـ `ScreenFrame.pixelAt`.
4. تدوس "احفظ"، فالـ repository يكتب في `colors` و`history`.
5. النيتف يبعت `libraryChanged`، والتطبيق الأساسي يحدّث المكتبة.

**الباليتة (F06):**
1. الصورة تتصغّر بـ `ScreenFrame.downscaled(256)`.
2. `Isolate.run(() => PaletteExtractor.extract(...))` يرجّع `List<PaletteSwatch>`.
3. الـ cubit يعرضها، و"احفظ" بيكتب في `palettes` و`palette_swatches`.
