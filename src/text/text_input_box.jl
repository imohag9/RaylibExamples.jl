using RaylibWrapper
using Printf

# --- Global Constants ---
const SCREEN_WIDTH = 800
const SCREEN_HEIGHT = 450
const MAX_INPUT_CHARS = 9

#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    # Initialization
    #--------------------------------------------------------------------------------------
    InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "raylib [text] example - input box")

    # In Julia, we use a mutable String. We'll build a new string on each update.
    name = ""
    
    textBox = Rectangle(SCREEN_WIDTH / 2.0f0 - 100, 180, 225, 50)
    mouseOnText = false

    framesCounter = 0

    SetTargetFPS(60)
    #--------------------------------------------------------------------------------------

    # Main game loop
    while !WindowShouldClose()
        # Update
        #----------------------------------------------------------------------------------
        mouseOnText = CheckCollisionPointRec(GetMousePosition(), textBox)

        if mouseOnText
            # Set the window's cursor to the I-Beam
            SetMouseCursor(MOUSE_CURSOR_IBEAM)

            # Get char pressed (unicode character) on the queue
            key = GetCharPressed()

            # Check if more characters have been pressed on the same frame
            while key > 0
                # NOTE: Only allow keys in range [32..125] (printable ASCII)
                if (key >= 32) && (key <= 125) && (length(name) < MAX_INPUT_CHARS)
                    # Append the character to the string
                    name = name * Char(key)
                end

                key = GetCharPressed()  # Check next character in the queue
            end

            if IsKeyPressed(KEY_BACKSPACE)
                # Remove the last character from the string
                if !isempty(name)
                    # `prevind` is the robust way to handle Unicode, but for ASCII `1:end-1` is fine.
                    name = name[1:prevind(name, end)]
                end
            end
            
            framesCounter += 1
        else
            SetMouseCursor(MOUSE_CURSOR_DEFAULT)
            framesCounter = 0
        end
        #----------------------------------------------------------------------------------

        # Draw
        #----------------------------------------------------------------------------------
        BeginDrawing()
            ClearBackground(RAYWHITE)

            DrawText("PLACE MOUSE OVER INPUT BOX!", 240, 140, 20, GRAY)

            DrawRectangleRec(textBox, LIGHTGRAY)
            if mouseOnText
                DrawRectangleLines(round(Int, textBox.x), round(Int, textBox.y), round(Int, textBox.width), round(Int, textBox.height), RED)
            else
                DrawRectangleLines(round(Int, textBox.x), round(Int, textBox.y), round(Int, textBox.width), round(Int, textBox.height), DARKGRAY)
            end

            DrawText(name, round(Int, textBox.x) + 5, round(Int, textBox.y) + 8, 40, MAROON)

            DrawText(@sprintf("INPUT CHARS: %i/%i", length(name), MAX_INPUT_CHARS), 315, 250, 20, DARKGRAY)

            if mouseOnText
                if length(name) < MAX_INPUT_CHARS
                    # Draw blinking underscore char as a cursor
                    # Logic: `(framesCounter / 20)` flips between 0 and 1 every 20 frames
                    if (div(framesCounter, 20) % 2) == 0
                        cursor_x = round(Int, textBox.x) + 8 + MeasureText(name, 40)
                        cursor_y = round(Int, textBox.y) + 12
                        DrawText("_", cursor_x, cursor_y, 40, MAROON)
                    end
                else
                    DrawText("Press BACKSPACE to delete chars...", 230, 300, 20, GRAY)
                end
            end

        EndDrawing()
        #----------------------------------------------------------------------------------
    end

    # De-Initialization
    #--------------------------------------------------------------------------------------
    CloseWindow()
    #--------------------------------------------------------------------------------------
end

# Run the main function
main()