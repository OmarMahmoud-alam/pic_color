package com.omar.pic_color.capture

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.media.projection.MediaProjectionConfig
import android.media.projection.MediaProjectionManager
import android.os.Build
import android.os.Bundle

/**
 * Transparent activity that asks for screen-capture consent on behalf of the
 * bubble service, which cannot call startActivityForResult itself
 * (specs/001 research R1, R3).
 */
class ProjectionPermissionActivity : Activity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (savedInstanceState != null) return
        val manager = getSystemService(MediaProjectionManager::class.java)
        val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            // Whole screen only: "share one app" would make every other app black.
            manager.createScreenCaptureIntent(MediaProjectionConfig.createConfigForDefaultDisplay())
        } else {
            manager.createScreenCaptureIntent()
        }
        startActivityForResult(intent, REQUEST_CODE)
    }

    @Deprecated("Activity result API is not available on a plain Activity")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQUEST_CODE) deliver(resultCode, data)
        finish()
        overridePendingTransition(0, 0)
    }

    override fun onDestroy() {
        if (isFinishing) deliver(RESULT_CANCELED, null)
        super.onDestroy()
    }

    companion object {
        private const val REQUEST_CODE = 41
        private var callback: ((Int, Intent?) -> Unit)? = null

        /** [onResult] runs once, on the main thread. */
        fun request(context: Context, onResult: (resultCode: Int, data: Intent?) -> Unit) {
            callback = onResult
            context.startActivity(
                Intent(context, ProjectionPermissionActivity::class.java)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_NO_ANIMATION),
            )
        }

        private fun deliver(resultCode: Int, data: Intent?) {
            val pending = callback ?: return
            callback = null
            pending(resultCode, data)
        }
    }
}
