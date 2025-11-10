using RaylibWrapper

# Define the maximum number of positions to store in the trail
const MAX_TRAIL_LENGTH = 30

#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    # Initialization
    #--------------------------------------------------------------------------------------
    screenWidth = 800
    screenHeight = 450

    InitWindow(screenWidth, screenHeight, "raylib [shapes] example - mouse trail")

    # Array to store the history of mouse positions (our fixed-size queue).
    # Initialize with Vector2 objects containing 0.0f0 (Float32) to match C's Cfloat type.
    trailPositions = [Vector2(0.0f0, 0.0f0) for _ in 1:MAX_TRAIL_LENGTH]

    SetTargetFPS(60)
    #--------------------------------------------------------------------------------------

    # Main game loop
    while !WindowShouldClose()    # Detect window close button or ESC key
        # Update
        #----------------------------------------------------------------------------------
        mousePosition = GetMousePosition()

        # Shift all existing positions backward by one slot in the array.
        # The last element (the oldest position) is dropped.
        # We loop from the end of the array down to the second element.
        for i in MAX_TRAIL_LENGTH:-1:2
            trailPositions[i] = trailPositions[i - 1]
        end

        # Store the new, current mouse position at the start of the array (Index 1 in Julia)
        trailPositions[1] = mousePosition
        #----------------------------------------------------------------------------------

        # Draw
        #----------------------------------------------------------------------------------
        BeginDrawing()

            ClearBackground(BLACK)
            
            # Draw the trail by looping through the history array
            for i in 1:MAX_TRAIL_LENGTH
                # Ensure we skip drawing if the array slot hasn't been filled yet
                if (trailPositions[i].x != 0.0f0) || (trailPositions[i].y != 0.0f0)
                    
                    # Calculate relative trail strength (ratio is near 1.0 for new, near 0.0 for old)
                    # Note: Julia's loop index `i` goes from 1 to 30. The C equivalent `i` goes from 0 to 29.
                    # The formula (MAX_TRAIL_LENGTH - (i-1)) correctly maps the Julia index to the C logic.
                    ratio = (MAX_TRAIL_LENGTH - (i - 1)) / MAX_TRAIL_LENGTH
                    
                    # Fade effect: oldest positions are more transparent
                    # Fade (color, alpha) - alpha is 0.5 to 1.0 based on ratio
                    trailColor = Fade(SKYBLUE, ratio * 0.5f0 + 0.5f0)
                    
                    # Size effect: oldest positions are smaller
                    trailRadius = 15.0f0 * ratio
                    
                    DrawCircleV(trailPositions[i], trailRadius, trailColor)
                end
            end

            # Draw a distinct white circle for the current mouse position
            DrawCircleV(mousePosition, 15.0f0, WHITE)
            
            DrawText("Move the mouse to see the trail effect!", 10, screenHeight - 30, 20, LIGHTGRAY)

        EndDrawing()
        #----------------------------------------------------------------------------------
    end

    # De-Initialization
    #--------------------------------------------------------------------------------------
    CloseWindow()         # Close window and release resources
    #--------------------------------------------------------------------------------------
end

# Run the main function
main()