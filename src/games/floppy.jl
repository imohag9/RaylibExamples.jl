module FloppyGame

using RaylibWrapper
using Printf

#----------------------------------------------------------------------------------
# Some Defines
#----------------------------------------------------------------------------------
const MAX_TUBES = 100
const FLOPPY_RADIUS = 24
const TUBES_WIDTH = 80

#----------------------------------------------------------------------------------
# Types and Structures Definition
#----------------------------------------------------------------------------------
mutable struct Floppy
    position::Vector2
    radius::Int
    color::Color
end

mutable struct Tube
    rec::Rectangle
    color::Color
    active::Bool
end

#------------------------------------------------------------------------------------
# Global Variables Declaration
#------------------------------------------------------------------------------------
const screenWidth = 800
const screenHeight = 450

# Game state variables
gameOver = false
pause = false
score = 0
hiScore = 0

# Game objects
floppy = Floppy(Vector2(0, 0), 0, BLACK)
tubes = Vector{Tube}(undef, MAX_TUBES * 2)
tubesPos = Vector{Vector2}(undef, MAX_TUBES)
tubesSpeedX = 0
superfx = false

#------------------------------------------------------------------------------------
# Module Functions Definitions
#------------------------------------------------------------------------------------

# Initialize game variables
function InitGame()
    global gameOver, pause, score, hiScore, tubesSpeedX, superfx
    global floppy, tubes, tubesPos

    floppy.radius = FLOPPY_RADIUS
    floppy.position = Vector2(80, screenHeight / 2 - floppy.radius)
    tubesSpeedX = 2

    # Initialize tubes positions
    for i in 1:MAX_TUBES
        tubesPos[i] = Vector2(400 + 280 * (i - 1), -GetRandomValue(0, 120))
    end

    # Initialize tubes rectangles and state
    for i in 1:2:(MAX_TUBES*2)
        # Top tube
        tubes[i] = Tube(
            Rectangle(
                tubesPos[(i - 1) ÷ 2 + 1].x,
                tubesPos[(i - 1) ÷ 2 + 1].y,
                TUBES_WIDTH,
                255
            ),
            GRAY,
            true # Mark the pair as active for scoring
        )

        # Bottom tube
        tubes[i+1] = Tube(
            Rectangle(
                tubesPos[(i - 1) ÷ 2 + 1].x,
                600 + tubesPos[(i - 1) ÷ 2 + 1].y - 255,
                TUBES_WIDTH,
                255
            ),
            GRAY,
            false # Only one of the pair needs the active flag
        )
    end

    score = 0
    gameOver = false
    superfx = false
    pause = false
end

# Update game (one frame)
function UpdateGame()
    global gameOver, pause, score, hiScore, tubesSpeedX, superfx
    global floppy, tubes, tubesPos

    if !gameOver
        if IsKeyPressed(KEY_P)
            pause = !pause
        end

        if !pause
            # Move all tube positions
            for i in 1:MAX_TUBES
                tubesPos[i].x -= tubesSpeedX
            end

            # Update tube rectangles based on new positions
            for i in 1:2:(MAX_TUBES*2)
                tubes[i].rec.x = tubesPos[(i - 1) ÷ 2 + 1].x
                tubes[i+1].rec.x = tubesPos[(i - 1) ÷ 2 + 1].x
            end

            # Player movement
            if IsKeyDown(KEY_SPACE) && !gameOver
                floppy.position.y -= 3
            else
                floppy.position.y += 1
            end

            # Check Collisions
            for i in 1:(MAX_TUBES*2)
                if CheckCollisionCircleRec(floppy.position, floppy.radius, tubes[i].rec)
                    gameOver = true
                    pause = false
                # Check if we passed a tube to score
                elseif i % 2 != 0 && tubes[i].active && tubes[i].rec.x < floppy.position.x
                    score += 100
                    tubes[i].active = false
                    superfx = true

                    if score > hiScore
                        hiScore = score
                    end
                end
            end
        end
    else
        if IsKeyPressed(KEY_ENTER)
            InitGame()
            gameOver = false
        end
    end
end

# Draw game (one frame)
function DrawGame()
    BeginDrawing()
    ClearBackground(RAYWHITE)

    if !gameOver
        DrawCircle(round(Int, floppy.position.x), round(Int, floppy.position.y), floppy.radius, DARKGRAY)

        # Draw tubes
        for i in 1:(MAX_TUBES*2)
            DrawRectangleRec(tubes[i].rec, tubes[i].color)
        end

        # Draw flashing fx (one frame only)
        if superfx
            DrawRectangle(0, 0, screenWidth, screenHeight, WHITE)
            global superfx = false
        end

        score_text = @sprintf("%04i", score)
        hiscore_text = @sprintf("HI-SCORE: %04i", hiScore)

        DrawText(score_text, 20, 20, 40, GRAY)
        DrawText(hiscore_text, 20, 70, 20, LIGHTGRAY)

        if pause
            DrawText("GAME PAUSED", screenWidth ÷ 2 - MeasureText("GAME PAUSED", 40) ÷ 2, screenHeight ÷ 2 - 40, 40, GRAY)
        end
    else
        DrawText(
            "PRESS [ENTER] TO PLAY AGAIN",
            GetScreenWidth() ÷ 2 - MeasureText("PRESS [ENTER] TO PLAY AGAIN", 20) ÷ 2,
            GetScreenHeight() ÷ 2 - 50,
            20,
            GRAY
        )
    end

    EndDrawing()
end

# Unload game variables (not needed for this simple game)
function UnloadGame()
    # TODO: Unload any dynamic data if necessary
end

# Update and Draw (one frame)
function UpdateDrawFrame()
    UpdateGame()
    DrawGame()
end

#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    InitWindow(screenWidth, screenHeight, "classic game: floppy")
    InitGame()
    SetTargetFPS(60)

    # Main game loop
    while !WindowShouldClose()
        UpdateDrawFrame()
    end

    UnloadGame()
    CloseWindow()
end

# Run the game
main()
end
