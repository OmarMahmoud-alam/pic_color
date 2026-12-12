package com.omar.pic_color.capture

import java.nio.ByteBuffer

/**
 * Copies an RGBA_8888 image plane into a tightly packed `width * height * 4`
 * array, dropping the per-row padding (`rowStride - width * 4`) the driver adds.
 */
object RgbaPacker {
    private const val BYTES_PER_PIXEL = 4

    fun pack(
        source: ByteBuffer,
        width: Int,
        height: Int,
        rowStride: Int,
        pixelStride: Int = BYTES_PER_PIXEL,
    ): ByteArray {
        require(pixelStride == BYTES_PER_PIXEL) { "Expected RGBA_8888, pixelStride=$pixelStride" }
        val rowBytes = width * BYTES_PER_PIXEL
        require(rowStride >= rowBytes) { "rowStride $rowStride < row bytes $rowBytes" }

        val buffer = source.duplicate()
        val out = ByteArray(rowBytes * height)
        if (rowStride == rowBytes) {
            buffer.position(0)
            buffer.get(out, 0, out.size)
            return out
        }
        for (row in 0 until height) {
            buffer.position(row * rowStride)
            buffer.get(out, row * rowBytes, rowBytes)
        }
        return out
    }
}
