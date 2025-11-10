module AudioMusicStream

using RaylibWrapper




const screenWidth = 800
const screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [audio] example - music stream")

InitAudioDevice()#              // Initialize audio device

music = LoadMusicStream(joinpath(dirname(@__FILE__),"resources","country.mp3"))

PlayMusicStream(music)

timePlayed = 0.0#        // Time played normalized [0.0f..1.0f]
pause = false#             // Music playing paused

SetTargetFPS(30)#               // Set our game to run at 30 frames-per-second
#//--------------------------------------------------------------------------------------

#// Main game loop
while (!WindowShouldClose())#    // Detect window close button or ESC key
    #{
    #// Update
    #//----------------------------------------------------------------------------------
    UpdateMusicStream(music) #  // Update music buffer with new stream data

    #// Restart music playing (stop and play)
    if (IsKeyPressed(KEY_SPACE))
        StopMusicStream(music)
        PlayMusicStream(music)
    end

    #// Pause/Resume music playing
    if (IsKeyPressed(KEY_P))
        global pause = !pause

        if (pause)
            PauseMusicStream(music)
        else
            ResumeMusicStream(music)
        end
    end

    #// Get normalized time played for current music stream
    global timePlayed = GetMusicTimePlayed(music) / GetMusicTimeLength(music)

    if (timePlayed > 1.0)
        timePlayed = 1.0#
    end#   // Make sure time played is no longer than music
    #//----------------------------------------------------------------------------------

    #// Draw
    #//----------------------------------------------------------------------------------
    BeginDrawing()

    ClearBackground(RAYWHITE)

    DrawText("MUSIC SHOULD BE PLAYING!", 255, 150, 20, LIGHTGRAY)

    DrawRectangle(200, 200, 400, 12, LIGHTGRAY)
    DrawRectangle(200, 200, floor(timePlayed * 400.0), 12, MAROON)
    DrawRectangleLines(200, 200, 400, 12, GRAY)

    DrawText("PRESS SPACE TO RESTART MUSIC", 215, 250, 20, LIGHTGRAY)
    DrawText("PRESS P TO PAUSE/RESUME MUSIC", 208, 280, 20, LIGHTGRAY)

    EndDrawing()
    #//----------------------------------------------------------------------------------
end

#// De-Initialization
#//--------------------------------------------------------------------------------------
UnloadMusicStream(music)#;   // Unload music stream buffers from RAM

CloseAudioDevice()#         // Close audio device (music streaming is automatically stopped)

CloseWindow()

end