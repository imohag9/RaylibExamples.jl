module AudioMulti
using RaylibWrapper

# --- Global Constants ---
const SCREEN_WIDTH = 800
const SCREEN_HEIGHT = 450
const MAX_SOUNDS = 10

#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    # Initialization
    #--------------------------------------------------------------------------------------
    InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "raylib [audio] example - sound multi")
    InitAudioDevice()

    # Create a vector to hold the Sound objects
    soundArray = Vector{Sound}(undef, MAX_SOUNDS)

    # --- Load Sound and Aliases ---
    resource_dir = joinpath(dirname(@__FILE__), "resources")
    sound_path = joinpath(resource_dir, "sound.wav")
    
    # Load the audio file into the first slot (index 1). This is the 'source' sound
    # that owns the actual audio data in memory.
    soundArray[1] = LoadSound(sound_path)
    if !IsSoundValid(soundArray[1])
        println("Error: Could not load sound file '", sound_path, "'")
        CloseAudioDevice()
        CloseWindow()
        return
    end

    # Load aliases of the sound into the remaining slots. These do not load the data again;
    # they just create new 'players' for the same sound data.
    for i in 2:MAX_SOUNDS
        soundArray[i] = LoadSoundAlias(soundArray[1])
    end

    # Julia arrays are 1-based, so our index starts at 1
    currentSound = 1

    SetTargetFPS(60)
    #--------------------------------------------------------------------------------------

    # Main game loop
    while !WindowShouldClose()
        # Update
        #----------------------------------------------------------------------------------
        if IsKeyPressed(KEY_SPACE)
            # Play the sound at the current index in the array
            PlaySound(soundArray[currentSound])
            
            # Increment the index to use the next sound slot for the next play
            currentSound += 1

            # If the index goes out of bounds, wrap it back to the beginning
            if currentSound > MAX_SOUNDS
                currentSound = 1
            end
        end
        #----------------------------------------------------------------------------------

        # Draw
        #----------------------------------------------------------------------------------
        BeginDrawing()
            ClearBackground(RAYWHITE)
            DrawText("Press SPACE to PLAY a WAV sound!", 200, 180, 20, LIGHTGRAY)
            DrawText("You can press it multiple times to hear overlapping sounds.", 100, 220, 20, LIGHTGRAY)
            DrawFPS(10,10)
        EndDrawing()
        #----------------------------------------------------------------------------------
    end

    # De-Initialization
    #--------------------------------------------------------------------------------------
    # Unload the sound aliases first
    for i in 2:MAX_SOUNDS
        UnloadSoundAlias(soundArray[i])
    end
    # Unload the original source sound data
    UnloadSound(soundArray[1])

    CloseAudioDevice()
    CloseWindow()
    #--------------------------------------------------------------------------------------
end

# Run the main function
main()

end