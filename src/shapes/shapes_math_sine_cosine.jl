using RaylibWrapper
using Printf

# Wave points for sine/cosine visualization
const WAVE_POINTS = 36

#------------------------------------------------------------------------------------
# Helper function (recreated from C examples)
#------------------------------------------------------------------------------------

"""
Draws a line with alternating colored and blank segments.
"""
function DrawLineDashed(startPos::Vector2, endPos::Vector2, dashLength::Float32, spacing::Float32, color::Color)
    # Calculate the total length and direction of the line
    lineLength = Vector2Distance(startPos, endPos)
    direction = Vector2Normalize(Vector2Subtract(endPos, startPos))

    currentPos = 0.0f0
    while currentPos < lineLength
        # Calculate the start and end points of the current dash
        start = Vector2Add(startPos, Vector2Scale(direction, currentPos))
        # Ensure the dash doesn't extend beyond the end of the line
        finish = Vector2Add(startPos, Vector2Scale(direction, min(currentPos + dashLength, lineLength)))
        
        DrawLineV(start, finish, color)
        
        # Move to the start of the next dash
        currentPos += dashLength + spacing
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

    SetConfigFlags(FLAG_MSAA_4X_HINT)
    InitWindow(screenWidth, screenHeight, "raylib [shapes] example - math sine cosine")

    # Pre-allocate arrays for the wave points
    sinePoints = Vector{Vector2}(undef, WAVE_POINTS)
    cosPoints = Vector{Vector2}(undef, WAVE_POINTS)

    center = Vector2(screenWidth / 2.0f0 - 30.0f0, screenHeight / 2.0f0)
    start = Rectangle(20.0f0, screenHeight - 120.0f0, 200.0f0, 100.0f0)
    radius = 130.0f0

    # Use Refs to hold mutable values, similar to passing pointers in C for the GUI
    angle = Ref(0.0f0)
    pause = Ref(false)

    # Pre-calculate the points for the full sine and cosine waves
    for i in 0:(WAVE_POINTS - 1)
        t = i / (WAVE_POINTS - 1)
        currentAngle = t * 360.0f0 * DEG2RAD
        # Julia arrays are 1-based, so we use i + 1
        sinePoints[i + 1] = Vector2(start.x + t * start.width, start.y + start.height / 2.0f0 - sin(currentAngle) * (start.height / 2.0f0))
        cosPoints[i + 1] = Vector2(start.x + t * start.width, start.y + start.height / 2.0f0 - cos(currentAngle) * (start.height / 2.0f0))
    end

    SetTargetFPS(60)
    #--------------------------------------------------------------------------------------

    # --- Manual GUI Element Setup ---
    sliderRec = Rectangle(640, 40, 120, 20)
    toggleRec = Rectangle(640, 70, 120, 20)
    groupBoxRec = Rectangle(620, 110, 140, 170)
    isDraggingSlider = false
    # --- End Manual GUI Setup ---


    # Main game loop
    while !WindowShouldClose()    # Detect window close button or ESC key
        # Update
        #----------------------------------------------------------------------------------
        mousePos = GetMousePosition()

        # --- Manual GUI Logic ---
        # Handle pause toggle
        if CheckCollisionPointRec(mousePos, toggleRec) && IsMouseButtonPressed(MOUSE_LEFT_BUTTON)
            pause[] = !pause[]
        end

        # Handle angle slider
        if IsMouseButtonPressed(MOUSE_LEFT_BUTTON) && CheckCollisionPointRec(mousePos, sliderRec)
            isDraggingSlider = true
        end

        if isDraggingSlider
            new_angle = (mousePos.x - sliderRec.x) / sliderRec.width * 360.0f0
            angle[] = Clamp(new_angle, 0.0f0, 360.0f0)

            if IsMouseButtonReleased(MOUSE_LEFT_BUTTON)
                isDraggingSlider = false
            end
        end
        # --- End Manual GUI Logic ---

        # Main angle and trigonometric calculations
        angleRad = angle[] * DEG2RAD
        cosRad = cos(angleRad)
        sinRad = sin(angleRad)

        point = Vector2(center.x + cosRad * radius, center.y - sinRad * radius)
        limitMin = Vector2(center.x - radius, center.y - radius)
        limitMax = Vector2(center.x + radius, center.y + radius)

        complementary = 90.0f0 - angle[]
        supplementary = 180.0f0 - angle[]
        explementary = 360.0f0 - angle[]

        tangent = Clamp(tan(angleRad), -10.0f0, 10.0f0)
        cotangent = (abs(tangent) > 0.001f0) ? Clamp(1.0f0 / tangent, -radius, radius) : 0.0f0
        tangentPoint = Vector2(center.x + radius, center.y - tangent * radius)
        cotangentPoint = Vector2(center.x + cotangent * radius, center.y - radius)

        # Update angle if not paused
        if !isDraggingSlider
            angle[] = Wrap(angle[] + (!pause[] ? 1.0f0 : 0.0f0), 0.0f0, 360.0f0)
        end
        #----------------------------------------------------------------------------------

        # Draw
        #----------------------------------------------------------------------------------
        BeginDrawing()
            ClearBackground(RAYWHITE)

            # Draw side background for text and controls
            DrawLine(580, 0, 580, GetScreenHeight(), Color(218, 218, 218, 255))
            DrawRectangle(580, 0, GetScreenWidth(), GetScreenHeight(), Color(232, 232, 232, 255))

            # Base circle and axes
            DrawCircleLinesV(center, radius, GRAY)
            DrawLineEx(Vector2(center.x, limitMin.y), Vector2(center.x, limitMax.y), 1.0f0, GRAY)
            DrawLineEx(Vector2(limitMin.x, center.y), Vector2(limitMax.x, center.y), 1.0f0, GRAY)

            # Wave graph axes
            DrawLineEx(Vector2(start.x, start.y), Vector2(start.x, start.y + start.height), 2.0f0, GRAY)
            DrawLineEx(Vector2(start.x + start.width, start.y), Vector2(start.x + start.width, start.y + start.height), 2.0f0, GRAY)
            DrawLineEx(Vector2(start.x, start.y + start.height / 2), Vector2(start.x + start.width, start.y + start.height / 2), 2.0f0, GRAY)

            # Wave graph axis labels
            DrawText("1", start.x - 8, start.y, 6, GRAY)
            DrawText("0", start.x - 8, start.y + start.height / 2 - 6, 6, GRAY)
            DrawText("-1", start.x - 12, start.y + start.height - 8, 6, GRAY)
            DrawText("0", start.x - 2, start.y + start.height + 4, 6, GRAY)
            DrawText("360", start.x + start.width - 8, start.y + start.height + 4, 6, GRAY)

            # Sine (red - vertical)
            DrawLineEx(Vector2(center.x, center.y), Vector2(center.x, point.y), 2.0f0, RED)
            DrawLineDashed(Vector2(point.x, center.y), Vector2(point.x, point.y), 10.0f0, 4.0f0, RED)
            DrawText(@sprintf("Sine %.2f", sinRad), 640, 190, 6, RED)
            DrawCircleV(Vector2(start.x + (angle[] / 360.0f0) * start.width, start.y + ((-sinRad + 1) * start.height / 2.0f0)), 4.0f0, RED)
            DrawSplineLinear(sinePoints, WAVE_POINTS, 1.0f0, RED)

            # Cosine (blue - horizontal)
            DrawLineEx(Vector2(center.x, center.y), Vector2(point.x, center.y), 2.0f0, BLUE)
            DrawLineDashed(Vector2(center.x, point.y), Vector2(point.x, point.y), 10.0f0, 4.0f0, BLUE)
            DrawText(@sprintf("Cosine %.2f", cosRad), 640, 210, 6, BLUE)
            DrawCircleV(Vector2(start.x + (angle[] / 360.0f0) * start.width, start.y + ((-cosRad + 1) * start.height / 2.0f0)), 4.0f0, BLUE)
            DrawSplineLinear(cosPoints, WAVE_POINTS, 1.0f0, BLUE)

            # Tangent (purple)
            DrawLineEx(Vector2(limitMax.x, center.y), Vector2(limitMax.x, tangentPoint.y), 2.0f0, PURPLE)
            DrawLineDashed(center, tangentPoint, 10.0f0, 4.0f0, PURPLE)
            DrawText(@sprintf("Tangent %.2f", tangent), 640, 230, 6, PURPLE)

            # Cotangent (orange)
            DrawLineEx(Vector2(center.x, limitMin.y), Vector2(cotangentPoint.x, limitMin.y), 2.0f0, ORANGE)
            DrawLineDashed(center, cotangentPoint, 10.0f0, 4.0f0, ORANGE)
            DrawText(@sprintf("Cotangent %.2f", cotangent), 640, 250, 6, ORANGE)

            # Complementary angle (beige)
            DrawCircleSectorLines(center, radius * 0.6f0, -angle[], -90.0f0, 36, BEIGE)
            DrawText(@sprintf("Complementary  %.0f°", complementary), 640, 150, 6, BEIGE)

            # Supplementary angle (darkblue)
            DrawCircleSectorLines(center, radius * 0.5f0, -angle[], -180.0f0, 36, DARKBLUE)
            DrawText(@sprintf("Supplementary  %.0f°", supplementary), 640, 130, 6, DARKBLUE)

            # Explementary angle (pink)
            DrawCircleSectorLines(center, radius * 0.4f0, -angle[], -360.0f0, 36, PINK)
            DrawText(@sprintf("Explementary  %.0f°", explementary), 640, 170, 6, PINK)

            # Current angle - arc (lime), radius (black), endpoint (black)
            DrawCircleSectorLines(center, radius * 0.7f0, -angle[], 0.0f0, 36, LIME)
            DrawLineEx(Vector2(center.x, center.y), point, 2.0f0, BLACK)
            DrawCircleV(point, 4.0f0, BLACK)

            # Draw manual GUI controls
            #------------------------------------------------------------------------------
            # Group Box for Angle Values
            DrawRectangleLinesEx(groupBoxRec, 1, DARKGRAY)
            DrawRectangle(groupBoxRec.x, groupBoxRec.y - 1, groupBoxRec.width, 10, RAYWHITE) # Erase line behind text
            DrawText("Angle Values", groupBoxRec.x + 35, groupBoxRec.y - 10, 10, GRAY)


            # Toggle Button for Pause
            toggleTextColor = pause[] ? WHITE : DARKGRAY
            DrawRectangleRec(toggleRec, pause[] ? LIME : LIGHTGRAY)
            DrawRectangleLinesEx(toggleRec, 1, DARKGRAY)
            DrawText("Pause", toggleRec.x + 45, toggleRec.y + 6, 10, toggleTextColor)

            # Slider for Angle
            DrawRectangleRec(sliderRec, LIGHTGRAY) # Slider background
            DrawRectangleRec(Rectangle(sliderRec.x, sliderRec.y, (angle[]/360.0f0)*sliderRec.width, sliderRec.height), LIME) # Slider fill
            DrawRectangleLinesEx(sliderRec, 1, DARKGRAY)
            DrawText(@sprintf("Angle: %.0f°", angle[]), sliderRec.x, sliderRec.y - 12, 10, DARKGRAY)
            #------------------------------------------------------------------------------

            DrawFPS(10, 10)

        EndDrawing()
        #----------------------------------------------------------------------------------
    end

    # De-Initialization
    #--------------------------------------------------------------------------------------
    CloseWindow()        # Close window and OpenGL context
    #--------------------------------------------------------------------------------------
end

# Run the main function
main()