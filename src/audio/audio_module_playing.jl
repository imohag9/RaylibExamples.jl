module AudioPlaying
using RaylibWrapper
using Printf

# --- Global Constants ---
const SCREEN_WIDTH = 800
const SCREEN_HEIGHT = 450
const MAX_CIRCLES = 64

# A mutable struct to hold the properties of each visualizer circle
mutable struct CircleWave
    position::Vector2
    radius::Cfloat
    alpha::Cfloat
    speed::Cfloat
    color::Color
end

#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    # Initialization
    #--------------------------------------------------------------------------------------
    SetConfigFlags(FLAG_MSAA_4X_HINT)
    InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "raylib [audio] example - module playing")
    InitAudioDevice()

    colors = [ORANGE, RED, GOLD, LIME, BLUE, VIOLET, BROWN, LIGHTGRAY, PINK,
              YELLOW, GREEN, SKYBLUE, PURPLE, BEIGE]

    # Create and initialize circles for the visual effect
    circles = Vector{CircleWave}(undef, MAX_CIRCLES)
    for i in 1:MAX_CIRCLES
        radius = Cfloat(GetRandomValue(10, 40))
        pos_x = Cfloat(GetRandomValue(round(Int, radius), round(Int, SCREEN_WIDTH - radius)))
        pos_y = Cfloat(GetRandomValue(round(Int, radius), round(Int, SCREEN_HEIGHT - radius)))
        
        circles[i] = CircleWave(
            Vector2(pos_x, pos_y),
            radius,
            0.0f0,
            GetRandomValue(1, 100) / 2000.0f0,
            colors[GetRandomValue(1, 14)] # Julia arrays are 1-based
        )
    end
    
    # Load music resource
    resource_dir = joinpath(dirname(@__FILE__), "resources")
    music = LoadMusicStream(joinpath(resource_dir, "mini1111.xm"))
    if !IsMusicValid(music)
        println("Error: could not load music file.")
        CloseAudioDevice()
        CloseWindow()
        return
    end

    # NOTE: In Raylib, music streams do not loop by default, so 'music.looping = false' is the default state.

    pitch = 1.0f0
    PlayMusicStream(music)
    pause = false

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
            pause = false
        end

        if IsKeyPressed(KEY_P)
            pause = !pause
            if pause PauseMusicStream(music)
            else ResumeMusicStream(music)
            end
        end

        if IsKeyDown(KEY_DOWN) pitch -= 0.01f0
        elseif IsKeyDown(KEY_UP) pitch += 0.01f0
        end
        SetMusicPitch(music, pitch)

        # Get timePlayed scaled to bar dimensions
        timePlayed = (GetMusicTimePlayed(music) / GetMusicTimeLength(music)) * (SCREEN_WIDTH - 40)
        # Ensure bar doesn't exceed max width if music stops slightly after its reported length
        if timePlayed > (SCREEN_WIDTH - 40) timePlayed = SCREEN_WIDTH - 40 end

        # Animate circles if not paused
        if !pause
            for i in 1:MAX_CIRCLES
                circles[i].alpha += circles[i].speed
                circles[i].radius += circles[i].speed * 10.0f0

                if circles[i].alpha > 1.0f0
                    circles[i].speed *= -1.0f0
                end

                if circles[i].alpha <= 0.0f0
                    circles[i].alpha = 0.0f0
                    circles[i].radius = Cfloat(GetRandomValue(10, 40))
                    circles[i].position.x = Cfloat(GetRandomValue(round(Int, circles[i].radius), round(Int, SCREEN_WIDTH - circles[i].radius)))
                    circles[i].position.y = Cfloat(GetRandomValue(round(Int, circles[i].radius), round(Int, SCREEN_HEIGHT - circles[i].radius)))
                    circles[i].color = colors[GetRandomValue(1, 14)]
                    circles[i].speed = GetRandomValue(1, 100) / 2000.0f0
                end
            end
        end
        #----------------------------------------------------------------------------------

        # Draw
        #----------------------------------------------------------------------------------
        BeginDrawing()
            ClearBackground(RAYWHITE)

            for i in 1:MAX_CIRCLES
                DrawCircleV(circles[i].position, circles[i].radius, Fade(circles[i].color, circles[i].alpha))
            end

            # Draw time bar
            DrawRectangle(20, SCREEN_HEIGHT - 20 - 12, SCREEN_WIDTH - 40, 12, LIGHTGRAY)
            DrawRectangle(20, SCREEN_HEIGHT - 20 - 12, round(Int, timePlayed), 12, MAROON)
            DrawRectangleLines(20, SCREEN_HEIGHT - 20 - 12, SCREEN_WIDTH - 40, 12, GRAY)

            # Draw help instructions
            DrawRectangle(20, 20, 425, 145, WHITE)
            DrawRectangleLines(20, 20, 425, 145, GRAY)
            DrawText("PRESS SPACE TO RESTART MUSIC", 40, 40, 20, BLACK)
            DrawText("PRESS P TO PAUSE/RESUME", 40, 70, 20, BLACK)
            DrawText("PRESS UP/DOWN TO CHANGE SPEED", 40, 100, 20, BLACK)
            DrawText(@sprintf("SPEED: %.2f", pitch), 40, 130, 20, MAROON)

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