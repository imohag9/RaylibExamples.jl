module AudioStreamEffects
using RaylibWrapper
using Printf
#TODO
#----------------------------------------------------------------------------------
# Global Variables for Audio Effects
#
# These need to be global so they can be accessed by the callback functions,
# which are called from a separate audio thread managed by Raylib.
#----------------------------------------------------------------------------------

# --- For Low-Pass Filter ---
const lpf_low = [0.0f0, 0.0f0] # Static state for the filter
const lpf_cutoff = 70.0f0 / 44100.0f0 # 70 Hz lowpass filter
const lpf_k = lpf_cutoff / (lpf_cutoff + 0.1591549431f0) # RC filter formula

# --- For Delay Effect ---
const delayBufferSize = 48000 * 2 # 1 second delay (sampleRate * channels)
const delayBuffer = zeros(Cfloat, delayBufferSize)
# Julia arrays are 1-based, so indices start at 1. We match the C code's offset logic.
delayReadIndex = 3
delayWriteIndex = 1

#------------------------------------------------------------------------------------
# Audio Processing Callback Functions
#
# These functions will be called by Raylib's audio thread to process audio chunks.
#------------------------------------------------------------------------------------

"""
Audio effect: lowpass filter.
This function matches the C signature `void func(void *buffer, unsigned int frames)`.
"""
function AudioProcessEffectLPF(buffer::Ptr{Cvoid}, frames::Cuint)
    global lpf_low
    
    # Safely interpret the raw C buffer as a Julia array of floats without copying
    bufferData = unsafe_wrap(Array, Ptr{Cfloat}(buffer), frames * 2)

    for i in 1:2:(frames * 2)
        l = bufferData[i]
        r = bufferData[i + 1]

        lpf_low[1] += lpf_k * (l - lpf_low[1])
        lpf_low[2] += lpf_k * (r - lpf_low[2])
        bufferData[i] = lpf_low[1]
        bufferData[i + 1] = lpf_low[2]
    end
end

"""
Audio effect: delay.
This function also matches the C signature `void func(void *buffer, unsigned int frames)`.
"""
function AudioProcessEffectDelay(buffer::Ptr{Cvoid}, frames::Cuint)
    global delayReadIndex, delayWriteIndex, delayBuffer, delayBufferSize

    bufferData = unsafe_wrap(Array, Ptr{Cfloat}(buffer), frames * 2)

    for i in 1:2:(frames * 2)
        # Read from the delay buffer
        leftDelay = delayBuffer[delayReadIndex]
        delayReadIndex += 1
        rightDelay = delayBuffer[delayReadIndex]
        delayReadIndex += 1
        
        # Wrap the read index if it reaches the end
        if delayReadIndex > delayBufferSize delayReadIndex = 1 end

        # Mix the current audio with the delayed audio
        bufferData[i] = 0.5f0 * bufferData[i] + 0.5f0 * leftDelay
        bufferData[i + 1] = 0.5f0 * bufferData[i + 1] + 0.5f0 * rightDelay

        # Write the new mixed audio back into the delay buffer for the next cycle
        delayBuffer[delayWriteIndex] = bufferData[i]
        delayWriteIndex += 1
        delayBuffer[delayWriteIndex] = bufferData[i + 1]
        delayWriteIndex += 1

        # Wrap the write index if it reaches the end
        if delayWriteIndex > delayBufferSize delayWriteIndex = 1 end
    end
end

#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    # Initialization
    #--------------------------------------------------------------------------------------
    screenWidth = 800
    screenHeight = 450

    InitWindow(screenWidth, screenHeight, "raylib [audio] example - stream effects")
    InitAudioDevice()

    # --- Load Resources ---
    resource_dir = joinpath(dirname(@__FILE__), "resources")
    music_path = joinpath(resource_dir, "country.mp3")
    music = LoadMusicStream(music_path)
    if !IsMusicValid(music)
        println("Error: could not load music file '", music_path, "'")
        CloseAudioDevice()
        CloseWindow()
        return
    end

    # --- Create C-callable function pointers from our Julia functions ---
    # This is the crucial step for the callback system to work.
    callback_signature = @cfunction($AudioProcessEffectLPF, Cvoid, (Ptr{Cvoid}, Cuint))
    lpf_processor = callback_signature
    
    callback_signature_delay = @cfunction($AudioProcessEffectDelay, Cvoid, (Ptr{Cvoid}, Cuint))
    delay_processor = callback_signature_delay

    PlayMusicStream(music)

    pause = false
    enableEffectLPF = false
    enableEffectDelay = false

    SetTargetFPS(60)
    #--------------------------------------------------------------------------------------

    # Main game loop
    while !WindowShouldClose()
        # Update
        #----------------------------------------------------------------------------------
        UpdateMusicStream(music)

        if IsKeyPressed(KEY_SPACE)
            StopMusicStream(music)
            PlayMusicStream(music)
        end

        if IsKeyPressed(KEY_P)
            pause = !pause
            if pause PauseMusicStream(music)
            else ResumeMusicStream(music)
            end
        end

        # Attach/Detach the Low-Pass Filter effect
        if IsKeyPressed(KEY_F)
            enableEffectLPF = !enableEffectLPF
            if enableEffectLPF AttachAudioStreamProcessor(music.stream, lpf_processor)
            else DetachAudioStreamProcessor(music.stream, lpf_processor)
            end
        end
        
        # Attach/Detach the Delay effect
        if IsKeyPressed(KEY_D)
            enableEffectDelay = !enableEffectDelay
            if enableEffectDelay AttachAudioStreamProcessor(music.stream, delay_processor)
            else DetachAudioStreamProcessor(music.stream, delay_processor)
            end
        end

        timePlayed = GetMusicTimePlayed(music) / GetMusicTimeLength(music)
        if timePlayed > 1.0f0 timePlayed = 1.0f0 end
        #----------------------------------------------------------------------------------

        # Draw
        #----------------------------------------------------------------------------------
        BeginDrawing()
            ClearBackground(RAYWHITE)

            DrawText("MUSIC SHOULD BE PLAYING!", 245, 150, 20, LIGHTGRAY)

            DrawRectangle(200, 180, 400, 12, LIGHTGRAY)
            DrawRectangle(200, 180, round(Int, timePlayed * 400.0f0), 12, MAROON)
            DrawRectangleLines(200, 180, 400, 12, GRAY)

            DrawText("PRESS SPACE TO RESTART MUSIC", 215, 230, 20, LIGHTGRAY)
            DrawText("PRESS P TO PAUSE/RESUME MUSIC", 208, 260, 20, LIGHTGRAY)

            lpf_status = enableEffectLPF ? "ON" : "OFF"
            delay_status = enableEffectDelay ? "ON" : "OFF"
            DrawText(@sprintf("PRESS F TO TOGGLE LPF EFFECT: %s", lpf_status), 200, 320, 20, GRAY)
            DrawText(@sprintf("PRESS D TO TOGGLE DELAY EFFECT: %s", delay_status), 180, 350, 20, GRAY)
        EndDrawing()
        #----------------------------------------------------------------------------------
    end

    # De-Initialization
    #--------------------------------------------------------------------------------------
    UnloadMusicStream(music)
    CloseAudioDevice()
    CloseWindow()
    #--------------------------------------------------------------------------------------
end

# Run the main function
main()

end