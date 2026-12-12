package com.omar.pic_color.overlay

/** Area the bubble may occupy: the screen minus system bars and cutouts. */
data class SafeArea(val left: Int, val top: Int, val right: Int, val bottom: Int)

/** Top-left corner of the bubble window, in screen pixels. */
data class BubbleOffset(val x: Int, val y: Int)

/** Bubble position as fractions (0..1) of the range it can move in. */
data class BubbleFraction(val x: Double, val y: Double)

/**
 * Pure placement math for the bubble window, so it can be unit-tested
 * without a device. All sizes are in pixels.
 */
class EdgeSnap(
    private val screenWidth: Int,
    private val screenHeight: Int,
    private val bubbleSize: Int,
    private val safe: SafeArea,
) {
    private val minX get() = safe.left
    private val maxX get() = maxOf(minX, screenWidth - safe.right - bubbleSize)
    private val minY get() = safe.top
    private val maxY get() = maxOf(minY, screenHeight - safe.bottom - bubbleSize)

    /** The nearest side edge, with the vertical position kept inside the safe area. */
    fun snap(offset: BubbleOffset): BubbleOffset {
        val centerX = offset.x + bubbleSize / 2
        val x = if (centerX < screenWidth / 2) minX else maxX
        return BubbleOffset(x, offset.y.coerceIn(minY, maxY))
    }

    fun clamp(offset: BubbleOffset): BubbleOffset =
        BubbleOffset(offset.x.coerceIn(minX, maxX), offset.y.coerceIn(minY, maxY))

    fun toFraction(offset: BubbleOffset): BubbleFraction = BubbleFraction(
        x = fraction(offset.x, minX, maxX),
        y = fraction(offset.y, minY, maxY),
    )

    fun fromFraction(fraction: BubbleFraction): BubbleOffset = BubbleOffset(
        x = minX + Math.round(fraction.x.coerceIn(0.0, 1.0) * (maxX - minX)).toInt(),
        y = minY + Math.round(fraction.y.coerceIn(0.0, 1.0) * (maxY - minY)).toInt(),
    )

    private fun fraction(value: Int, min: Int, max: Int): Double =
        if (max == min) 0.0 else ((value - min).toDouble() / (max - min)).coerceIn(0.0, 1.0)
}

/**
 * The ✕ target shown while dragging (research R8): bottom-center, above the
 * navigation bar. Pure so the hit test can be unit-tested.
 */
class DismissZone(
    screenWidth: Int,
    screenHeight: Int,
    safeBottom: Int,
    private val targetSize: Int,
    margin: Int,
) {
    val left: Int = (screenWidth - targetSize) / 2
    val top: Int = screenHeight - safeBottom - margin - targetSize

    private val centerX get() = left + targetSize / 2
    private val centerY get() = top + targetSize / 2

    /** True when the bubble's center is within reach of the target's center. */
    fun contains(bubble: BubbleOffset, bubbleSize: Int): Boolean {
        val dx = (bubble.x + bubbleSize / 2 - centerX).toLong()
        val dy = (bubble.y + bubbleSize / 2 - centerY).toLong()
        val reach = targetSize.toLong()
        return dx * dx + dy * dy <= reach * reach
    }
}
