using RaylibWrapper
using Printf # For @sprintf macro

#------------------------------------------------------------------------------------
# Custom GUI Implementation (to replace missing raygui functions)
#------------------------------------------------------------------------------------

"""
A simple slider control implemented with basic Raylib functions.
Modifies the value passed in `value_ref` based on mouse interaction.
"""
function do_slider_bar(rect::Rectangle, text_left::String, text_right::String, value_ref::Ref{Cfloat}, min_val::Real, max_val::Real)
    value = value_ref[]
    range = max_val - min_val

    # Check for mouse interaction
    if CheckCollisionPointRec(GetMousePosition(), rect) && IsMouseButtonDown(MOUSE_BUTTON_LEFT)
        # Get new value based on mouse position
        mouse_x = GetMousePosition().x
        new_value = (mouse_x - rect.x) / rect.width * range + min_val
        value = clamp(new_value, Cfloat(min_val), Cfloat(max_val))
        value_ref[] = value # Update the original variable
    end

    # Draw the slider
    DrawRectangleRec(rect, Fade(LIGHTGRAY, 0.3f0)) # Background bar
    knob_width = 10
    knob_pos_x = rect.x + ( (value - min_val) / range) * (rect.width - knob_width)
    DrawRectangle(round(Int, knob_pos_x), round(Int, rect.y), knob_width, round(Int, rect.height), MAROON)

    # Draw text
    DrawText(text_left, round(Int, rect.x) - 100, round(Int, rect.y + 5), 10, DARKGRAY)
    DrawText(text_right, round(Int, rect.x + rect.width + 10), round(Int, rect.y + 5), 10, DARKGRAY)
end

"""
A simple checkbox control implemented with basic Raylib functions.
Toggles the boolean value passed in `checked_ref`.
"""
function do_check_box(rect::Rectangle, text::String, checked_ref::Ref{Bool})
    is_checked = checked_ref[]
    box_rec = Rectangle(rect.x, rect.y, rect.width, rect.height)

    # Check for mouse interaction
    if CheckCollisionPointRec(GetMousePosition(), box_rec) && IsMouseButtonPressed(MOUSE_BUTTON_LEFT)
        is_checked = !is_checked
        checked_ref[] = is_checked # Update the original variable
    end

    # Draw the checkbox
    DrawRectangleLinesEx(box_rec, 1, DARKGRAY)
    if is_checked
        DrawRectangle(round(Int, rect.x), round(Int, rect.y), round(Int, rect.width), round(Int, rect.height), DARKGRAY)
    end

    # Draw text
    DrawText(text, round(Int, rect.x + rect.width + 10), round(Int, rect.y + 5), 10, DARKGRAY)
end

    const screenWidth = 800
    const screenHeight = 450
#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    # Initialization
    #--------------------------------------------------------------------------------------


    InitWindow(screenWidth, screenHeight, "raylib [shapes] example - ring drawing")

    center = Vector2((GetScreenWidth() - 300) / 2.0f0, GetScreenHeight() / 2.0f0)

    # Use Refs to allow modification by the GUI functions
    innerRadius = Ref{Cfloat}(80.0f0)
    outerRadius = Ref{Cfloat}(190.0f0)
    startAngle = Ref{Cfloat}(0.0f0)
    endAngle = Ref{Cfloat}(360.0f0)
    segments = Ref{Cfloat}(0.0f0)

    drawRing = Ref{Bool}(true)
    drawRingLines = Ref{Bool}(false)
    drawCircleLines = Ref{Bool}(false)

    SetTargetFPS(60)
    #--------------------------------------------------------------------------------------

    # Main game loop
    while !WindowShouldClose()
        # Update
        #----------------------------------------------------------------------------------
        # All variable updates happen inside the custom GUI functions called below
        #----------------------------------------------------------------------------------

        # Draw
        #----------------------------------------------------------------------------------
        BeginDrawing()
            ClearBackground(RAYWHITE)

            DrawLine(500, 0, 500, GetScreenHeight(), Fade(LIGHTGRAY, 0.6f0))
            DrawRectangle(500, 0, GetScreenWidth() - 500, GetScreenHeight(), Fade(LIGHTGRAY, 0.3f0))

            # Dereference the Refs with `[]` to get their current value for drawing
            segs = segments[] < 4 ? 0 : round(Int, segments[]) # If segments are too low, raylib draws a full circle automatically
            
            if drawRing[]
                DrawRing(center, innerRadius[], outerRadius[], startAngle[], endAngle[], segs, Fade(MAROON, 0.3f0))
            end
            if drawRingLines[]
                DrawRingLines(center, innerRadius[], outerRadius[], startAngle[], endAngle[], segs, Fade(BLACK, 0.4f0))
            end
            if drawCircleLines[]
                DrawCircleSectorLines(center, outerRadius[], startAngle[], endAngle[], segs, Fade(BLACK, 0.4f0))
            end

            # Draw GUI controls
            #------------------------------------------------------------------------------
            do_slider_bar(Rectangle(600, 40, 120, 20), "StartAngle", @sprintf("%.2f", startAngle[]), startAngle, -450, 450)
            do_slider_bar(Rectangle(600, 70, 120, 20), "EndAngle", @sprintf("%.2f", endAngle[]), endAngle, -450, 450)

            do_slider_bar(Rectangle(600, 140, 120, 20), "InnerRadius", @sprintf("%.2f", innerRadius[]),  innerRadius, 0, 100)
            do_slider_bar(Rectangle(600, 170, 120, 20), "OuterRadius", @sprintf("%.2f", outerRadius[]), outerRadius, 0, 200)

            do_slider_bar(Rectangle(600, 240, 120, 20), "Segments", @sprintf("%.0f", segments[]), segments, 0, 100)
            
            do_check_box(Rectangle(600, 320, 20, 20), "Draw Ring", drawRing)
            do_check_box(Rectangle(600, 350, 20, 20), "Draw RingLines", drawRingLines)
            do_check_box(Rectangle(600, 380, 20, 20), "Draw CircleLines", drawCircleLines)
            #------------------------------------------------------------------------------

            minSegments = ceil(Int, (endAngle[] - startAngle[]) / 90)
            mode_text = (segments[] >= minSegments) ? "MANUAL" : "AUTO"
            mode_color = (segments[] >= minSegments) ? MAROON : DARKGRAY
            DrawText("MODE: $mode_text", 600, 270, 10, mode_color)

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