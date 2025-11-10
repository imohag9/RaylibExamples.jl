using RaylibWrapper
using Printf # Import the Printf standard library for the @sprintf macro

# --- Global Constants ---
const SCREEN_WIDTH = 800
const SCREEN_HEIGHT = 450

#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    # Initialization
    #--------------------------------------------------------------------------------------
    InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "raylib [text] example - format text")

    # Initialize variables
    score = 100020
    hiscore = 200450
    lives = 5

    SetTargetFPS(60)
    #--------------------------------------------------------------------------------------

    # Main game loop
    while !WindowShouldClose()
        # Update
        #----------------------------------------------------------------------------------
        # No update logic in this example
        #----------------------------------------------------------------------------------

        # Draw
        #----------------------------------------------------------------------------------
        BeginDrawing()

            ClearBackground(RAYWHITE)

            # Draw formatted text using Julia's @sprintf macro
            # %08i -> Pad integer with leading zeros to a width of 8
            DrawText(@sprintf("Score: %08i", score), 200, 80, 20, RED)

            # %08i -> Pad integer with leading zeros to a width of 8
            DrawText(@sprintf("HiScore: %08i", hiscore), 200, 120, 20, GREEN)

            # %02i -> Pad integer with leading zeros to a width of 2
            DrawText(@sprintf("Lives: %02i", lives), 200, 160, 40, BLUE)

            # %02.02f -> Pad float to width of 2 (integer part) and show 2 decimal places
            frame_time_ms = GetFrameTime() * 1000
            DrawText(@sprintf("Elapsed Time: %02.02f ms", frame_time_ms), 200, 220, 20, BLACK)
            
            DrawFPS(10, 10)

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