package com.omar.pic_color.widget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ClipData
import android.content.ClipboardManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.database.sqlite.SQLiteDatabase
import android.graphics.Color
import android.os.Build
import android.view.View
import android.widget.RemoteViews
import android.widget.Toast
import com.omar.pic_color.MainActivity
import com.omar.pic_color.R

/**
 * F29: the favourite palette (else the newest one) on the home screen.
 * Tapping a color copies its hex. Read-only on the app's own database; it
 * is refreshed by [updateAll] after every save.
 */
class PaletteWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val palette = readPalette(context)
        for (id in ids) manager.updateAppWidget(id, build(context, palette))
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == ACTION_COPY) {
            val hex = intent.getStringExtra(EXTRA_HEX) ?: return
            val clipboard = context.getSystemService(ClipboardManager::class.java)
            clipboard.setPrimaryClip(ClipData.newPlainText("color", hex))
            // Android 13+ shows its own copy confirmation.
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
                Toast.makeText(context, hex, Toast.LENGTH_SHORT).show()
            }
            return
        }
        super.onReceive(context, intent)
    }

    private class Palette(val name: String, val colors: List<Int>)

    private fun readPalette(context: Context): Palette? {
        val file = context.getDatabasePath(DB_NAME)
        if (!file.exists()) return null
        return try {
            SQLiteDatabase.openDatabase(file.path, null, SQLiteDatabase.OPEN_READONLY).use { db ->
                db.rawQuery(
                    "SELECT id, name, source_package, source_label FROM palettes " +
                        "ORDER BY is_favorite DESC, created_at DESC LIMIT 1",
                    null,
                ).use { row ->
                    if (!row.moveToFirst()) return null
                    val id = row.getLong(0)
                    val name = row.getString(1).orEmpty().ifBlank {
                        when (row.getString(2)) {
                            GALLERY_PACKAGE -> context.getString(R.string.widget_gallery)
                            CAMERA_PACKAGE -> context.getString(R.string.widget_camera)
                            else -> row.getString(3) ?: context.getString(R.string.widget_label)
                        }
                    }
                    val colors = mutableListOf<Int>()
                    db.rawQuery(
                        "SELECT argb FROM palette_swatches WHERE palette_id = ? ORDER BY position LIMIT $MAX_CELLS",
                        arrayOf(id.toString()),
                    ).use { swatch ->
                        while (swatch.moveToNext()) colors.add(swatch.getLong(0).toInt())
                    }
                    Palette(name, colors)
                }
            }
        } catch (_: Exception) {
            null
        }
    }

    private fun build(context: Context, palette: Palette?): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.palette_widget)
        val open = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE,
        )
        views.setOnClickPendingIntent(R.id.widget_title, open)
        if (palette == null || palette.colors.isEmpty()) {
            views.setTextViewText(R.id.widget_title, context.getString(R.string.widget_empty))
            views.setViewVisibility(R.id.widget_cells, View.GONE)
            return views
        }
        views.setTextViewText(R.id.widget_title, palette.name)
        views.setViewVisibility(R.id.widget_cells, View.VISIBLE)
        CELLS.forEachIndexed { index, cell ->
            val color = palette.colors.getOrNull(index)
            if (color == null) {
                views.setViewVisibility(cell, View.GONE)
                return@forEachIndexed
            }
            val hex = String.format("#%06X", color and 0xFFFFFF)
            views.setViewVisibility(cell, View.VISIBLE)
            views.setInt(cell, "setBackgroundColor", color or 0xFF000000.toInt())
            views.setTextViewText(cell, hex)
            views.setTextColor(cell, inkOn(color))
            val copy = Intent(context, PaletteWidgetProvider::class.java)
                .setAction(ACTION_COPY)
                .putExtra(EXTRA_HEX, hex)
            views.setOnClickPendingIntent(
                cell,
                PendingIntent.getBroadcast(
                    context,
                    index,
                    copy,
                    PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
                ),
            )
        }
        return views
    }

    /** Black or white, whichever reads better (WCAG luminance). */
    private fun inkOn(color: Int): Int {
        fun lin(c: Int): Double {
            val s = c / 255.0
            return if (s <= 0.04045) s / 12.92 else Math.pow((s + 0.055) / 1.055, 2.4)
        }
        val l = 0.2126 * lin(Color.red(color)) + 0.7152 * lin(Color.green(color)) +
            0.0722 * lin(Color.blue(color))
        return if (l > 0.179) Color.BLACK else Color.WHITE
    }

    companion object {
        private const val DB_NAME = "pic_color.db"

        /** `CapturedScreen.galleryPackage` on the Dart side (F27). */
        private const val GALLERY_PACKAGE = "pic_color.gallery"

        /** `CapturedScreen.cameraPackage` on the Dart side (F26). */
        private const val CAMERA_PACKAGE = "pic_color.camera"
        private const val MAX_CELLS = 6
        private const val ACTION_COPY = "com.omar.pic_color.widget.COPY"
        private const val EXTRA_HEX = "hex"
        private val CELLS = intArrayOf(
            R.id.widget_cell_0, R.id.widget_cell_1, R.id.widget_cell_2,
            R.id.widget_cell_3, R.id.widget_cell_4, R.id.widget_cell_5,
        )

        /** Redraws every placed widget (after a save, F29). */
        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, PaletteWidgetProvider::class.java))
            if (ids.isEmpty()) return
            context.sendBroadcast(
                Intent(context, PaletteWidgetProvider::class.java)
                    .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
                    .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids),
            )
        }
    }
}
