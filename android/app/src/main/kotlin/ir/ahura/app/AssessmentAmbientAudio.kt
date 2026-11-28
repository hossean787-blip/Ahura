package ir.ahura.app

import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioTrack
import kotlin.math.PI
import kotlin.math.exp
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sin

/**
 * Original, locally synthesized ambient soundscape. No third-party recording or
 * copyrighted melody is bundled. Playback is always user-initiated and optional.
 */
internal class AssessmentAmbientAudio {
    private val sampleRate = 22050
    @Volatile private var running = false
    @Volatile private var targetVolume = 0.12
    private var track: AudioTrack? = null
    private var worker: Thread? = null

    @Synchronized
    fun start(volume: Double) {
        targetVolume = volume.coerceIn(0.02, 0.22)
        if (running) return

        val minimumBuffer = AudioTrack.getMinBufferSize(
            sampleRate,
            AudioFormat.CHANNEL_OUT_MONO,
            AudioFormat.ENCODING_PCM_16BIT,
        )
        val bufferSize = max(if (minimumBuffer > 0) minimumBuffer else sampleRate / 2, sampleRate / 2)
        val audioTrack = AudioTrack(
            AudioManager.STREAM_MUSIC,
            sampleRate,
            AudioFormat.CHANNEL_OUT_MONO,
            AudioFormat.ENCODING_PCM_16BIT,
            bufferSize,
            AudioTrack.MODE_STREAM,
        )
        check(audioTrack.state == AudioTrack.STATE_INITIALIZED) { "Audio output could not be initialized." }

        track = audioTrack
        running = true
        audioTrack.play()
        worker = Thread({ synthesize(audioTrack) }, "AhuraAssessmentAmbient").apply {
            priority = Thread.NORM_PRIORITY
            start()
        }
    }

    fun setVolume(volume: Double) {
        targetVolume = volume.coerceIn(0.02, 0.22)
    }

    @Synchronized
    fun stop() {
        if (!running && track == null) return
        running = false
        worker?.join(600)
        worker = null
        track?.let { audioTrack ->
            try {
                if (audioTrack.state == AudioTrack.STATE_INITIALIZED) {
                    audioTrack.pause()
                    audioTrack.flush()
                }
            } catch (_: IllegalStateException) {
                // Release still runs if playback was interrupted by the OS.
            } finally {
                audioTrack.release()
            }
        }
        track = null
    }

    private fun synthesize(audioTrack: AudioTrack) {
        val buffer = ShortArray(512)
        var sampleIndex = 0L
        val chords = arrayOf(
            doubleArrayOf(130.81, 164.81, 196.00, 261.63),
            doubleArrayOf(110.00, 146.83, 164.81, 220.00),
            doubleArrayOf(87.31, 130.81, 174.61, 220.00),
            doubleArrayOf(98.00, 146.83, 196.00, 246.94),
        )
        val softNotes = doubleArrayOf(523.25, 392.00, 440.00, 329.63, 392.00, 493.88, 440.00, 392.00)

        while (running) {
            for (index in buffer.indices) {
                val time = sampleIndex.toDouble() / sampleRate
                val chord = chords[(time / 12.0).toInt() % chords.size]
                var signal = 0.0
                for (noteIndex in chord.indices) {
                    val amplitude = when (noteIndex) {
                        0 -> 0.24
                        1 -> 0.15
                        2 -> 0.12
                        else -> 0.08
                    }
                    val phase = 2.0 * PI * chord[noteIndex] * time
                    signal += sin(phase) * amplitude
                    signal += sin(phase * 2.0) * amplitude * 0.08
                }

                val melodyIndex = (time / 3.0).toInt() % softNotes.size
                val noteAge = time % 3.0
                val noteEnvelope = exp(-noteAge * 1.3) * if (noteAge < 0.04) noteAge / 0.04 else 1.0
                signal += sin(2.0 * PI * softNotes[melodyIndex] * time) * 0.07 * noteEnvelope

                val fadeIn = min(1.0, time / 3.0)
                val sample = (signal * targetVolume * fadeIn * 0.7).coerceIn(-0.95, 0.95)
                buffer[index] = (sample * Short.MAX_VALUE).toInt().toShort()
                sampleIndex++
            }
            if (audioTrack.write(buffer, 0, buffer.size) < 0) break
        }
    }
}
