using RaylibWrapper

const MAX_FRAME_SPEED = 15
const MIN_FRAME_SPEED = 1

#------------------------------------------------------------------------------------
# NOTE: To avoid Julia's soft scope issues with global variables in loops,
# the common practice is to wrap your main script logic in a function.
# This version uses the `global` keyword to demonstrate the direct fix.
#------------------------------------------------------------------------------------

# Initialization
#--------------------------------------------------------------------------------------
const screenWidth = 800
const screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [textures] example - sprite animation")

# These are now global variables
scarfy = LoadTexture(joinpath(dirname(@__FILE__), "resources", "scarfy.png"))
position = Vector2(350.0f0, 280.0f0)
frameRec = Rectangle(0.0f0, 0.0f0, Cfloat(scarfy.width / 6), Cfloat(scarfy.height))
currentFrame = 0
framesCounter = 0
framesSpeed = 8

SetTargetFPS(60)
#--------------------------------------------------------------------------------------

# Main game loop
while !WindowShouldClose()    # Detect window close button or ESC key
    # Update
    #----------------------------------------------------------------------------------
    global framesCounter += 1

    if framesCounter >= (60 ÷ framesSpeed)
        global framesCounter = 0
        global currentFrame += 1

        if currentFrame > 5
            global currentFrame = 0
        end


        frameRec.x = Cfloat(currentFrame) * Cfloat(scarfy.width / 6)
    end

    # Control frames speed
    if IsKeyPressed(KEY_RIGHT)
        global framesSpeed += 1
    elseif IsKeyPressed(KEY_LEFT)
        global framesSpeed -= 1
    end

    # `clamp` returns a new value, so we must use `global` for the assignment.
    global framesSpeed = clamp(framesSpeed, MIN_FRAME_SPEED, MAX_FRAME_SPEED)
    #----------------------------------------------------------------------------------

    # Draw
    #----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(RAYWHITE)

        DrawTexture(scarfy, 15, 40, WHITE)
        DrawRectangleLines(15, 40, scarfy.width, scarfy.height, LIME)
        DrawRectangleLines(15 + round(Int, frameRec.x), 40 + round(Int, frameRec.y), round(Int, frameRec.width), round(Int, frameRec.height), RED)

        DrawText("FRAME SPEED: ", 165, 210, 10, DARKGRAY)
        DrawText("$(lpad(framesSpeed, 2, '0')) FPS", 575, 210, 10, DARKGRAY)
        DrawText("PRESS RIGHT/LEFT KEYS to CHANGE SPEED!", 290, 240, 10, DARKGRAY)

        for i in 0:(MAX_FRAME_SPEED - 1)
            if i < framesSpeed
                DrawRectangle(250 + 21 * i, 205, 20, 20, RED)
            end
            DrawRectangleLines(250 + 21 * i, 205, 20, 20, MAROON)
        end

        DrawTextureRec(scarfy, frameRec, position, WHITE)

        DrawText("(c) Scarfy sprite by Eiden Marsal", screenWidth - 200, screenHeight - 20, 10, GRAY)

    EndDrawing()
    #----------------------------------------------------------------------------------
end

# De-Initialization
#--------------------------------------------------------------------------------------
UnloadTexture(scarfy)
CloseWindow()
#--------------------------------------------------------------------------------------