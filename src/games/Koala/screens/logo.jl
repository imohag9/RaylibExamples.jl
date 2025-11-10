@enum LogoState STATE_BLINK STATE_BARS_TOPLEFT STATE_BARS_BOTTOMRIGHT STATE_TEXT_FADE

mutable struct LogoScreen
    finishScreen::Int
    framesCounter::Int
    lettersCount::Int
    logoPosition::Vector2
    topSideRecWidth::Int
    leftSideRecHeight::Int
    bottomSideRecWidth::Int
    rightSideRecHeight::Int
    state::LogoState
    alpha::Float32
end

function init_logo_screen(game::Game)
    return LogoScreen(
        0, 0, 0,
        Vector2(game.screenWidth/2 - 128, game.screenHeight/2 - 128),
        16, 16, 16, 16,
        STATE_BLINK,
        1.0
    )
end

function update_logo_screen!(s::LogoScreen)
    if s.state == STATE_BLINK
        s.framesCounter += 1
        if s.framesCounter == 80
            s.state = STATE_BARS_TOPLEFT
            s.framesCounter = 0
        end
    elseif s.state == STATE_BARS_TOPLEFT
        s.topSideRecWidth += 8
        s.leftSideRecHeight += 8
        if s.topSideRecWidth == 256
            s.state = STATE_BARS_BOTTOMRIGHT
        end
    elseif s.state == STATE_BARS_BOTTOMRIGHT
        s.bottomSideRecWidth += 8
        s.rightSideRecHeight += 8
        if s.bottomSideRecWidth == 256
            s.state = STATE_TEXT_FADE
        end
    elseif s.state == STATE_TEXT_FADE
        s.framesCounter += 1
        if s.lettersCount < 10
            # Every 12 frames, one more letter!
            if s.framesCounter > 0 && s.framesCounter % 12 == 0
                s.lettersCount += 1
            end
        else
            if s.framesCounter > 200
                s.alpha -= 0.02
                if s.alpha <= 0.0
                    s.alpha = 0.0
                    s.finishScreen = 1
                end
            end
        end
    end
end

function draw_logo_screen(s::LogoScreen, game::Game)
    lp = s.logoPosition # shorthand
    if s.state == STATE_BLINK
        if (s.framesCounter ÷ 10) % 2 == 1
            DrawRectangle(round(Int, lp.x), round(Int, lp.y), 16, 16, BLACK)
        end
    elseif s.state <= STATE_BARS_BOTTOMRIGHT
        DrawRectangle(round(Int, lp.x), round(Int, lp.y), s.topSideRecWidth, 16, BLACK)
        DrawRectangle(round(Int, lp.x), round(Int, lp.y), 16, s.leftSideRecHeight, BLACK)

        if s.state == STATE_BARS_BOTTOMRIGHT
            DrawRectangle(round(Int, lp.x + 240), round(Int, lp.y), 16, s.rightSideRecHeight, BLACK)
            DrawRectangle(round(Int, lp.x), round(Int, lp.y + 240), s.bottomSideRecWidth, 16, BLACK)
        end
    elseif s.state == STATE_TEXT_FADE
        DrawRectangle(round(Int, lp.x), round(Int, lp.y), s.topSideRecWidth, 16, Fade(BLACK, s.alpha))
        DrawRectangle(round(Int, lp.x), round(Int, lp.y + 16), 16, s.leftSideRecHeight - 32, Fade(BLACK, s.alpha))
        DrawRectangle(round(Int, lp.x + 240), round(Int, lp.y + 16), 16, s.rightSideRecHeight - 32, Fade(BLACK, s.alpha))
        DrawRectangle(round(Int, lp.x), round(Int, lp.y + 240), s.bottomSideRecWidth, 16, Fade(BLACK, s.alpha))
        DrawRectangle(round(Int, game.screenWidth/2 - 112), round(Int, game.screenHeight/2 - 112), 224, 224, Fade(RAYWHITE, s.alpha))
        
        DrawText("raylib", round(Int, game.screenWidth/2 - 44), round(Int, game.screenHeight/2 + 48), 50, Fade(BLACK, s.alpha))
        
        if s.framesCounter > 20
            DrawText("powered by", round(Int, lp.x), round(Int, lp.y - 27), 20, Fade(DARKGRAY, s.alpha))
        end
    end
end

finish_logo_screen(s::LogoScreen) = s.finishScreen == 1