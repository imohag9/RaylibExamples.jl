@enum EndingCounterState DELAY SEASONS LEAVES KILLS REPLAY

mutable struct EndingScreen
    finishScreen::Int
    framesCounter::Int
    
    # Animation state and counters
    state::EndingCounterState
    seasonsCounter::Int
    leavesCounter::Int
    scoreCounter::Int
    clockRotation::Float32
    
    # Final values from the game run
    finalSeasons::Int
    finalLeaves::Int
    finalScore::Int
    initClockRotation::Float32
    finalClockRotation::Float32
    
    # Replay logic
    replayTimer::Int
    replaying::Bool
end

function init_ending_screen(game::Game)
    init_rot = if game.initSeason == SUMMER; 225; elseif game.initSeason == FALL; 135; elseif game.initSeason == WINTER; 45; else 315; end
    years_elapsed = game.seasons ÷ 4
    final_rot = if game.seasonState == SUMMER; 225 + 360*years_elapsed; elseif game.seasonState == FALL; 135 + 360*years_elapsed; elseif game.seasonState == WINTER; 45 + 360*years_elapsed; else 315 + 360*years_elapsed; end

    return EndingScreen(
        0, -10,
        DELAY,
        0, 0, 0,
        Cfloat(init_rot),
        game.seasons,
        game.currentLeaves,
        game.score,
        Cfloat(init_rot),
        Cfloat(final_rot),
        0, false
    )
end

function update_ending_screen!(s::EndingScreen, game::Game)
    s.framesCounter += 1
    
    # Animation State Machine
    if s.state == DELAY
        if s.framesCounter >= 10; s.state = SEASONS; s.framesCounter = 0; end
        
    elseif s.state == SEASONS
        duration = 90.0
        if s.framesCounter <= duration
            s.seasonsCounter = round(Int, linear_ease_in(s.framesCounter, 0, s.finalSeasons, duration))
            s.clockRotation = linear_ease_in(s.framesCounter, s.initClockRotation, s.finalClockRotation - s.initClockRotation, duration)
        else
            s.seasonsCounter = s.finalSeasons # Ensure final value is exact
            s.clockRotation = s.finalClockRotation
            s.state = LEAVES
            s.framesCounter = 0
        end
        if IsKeyPressed(KEY_ENTER) # Allow skipping animation
            s.seasonsCounter = s.finalSeasons; s.clockRotation = s.finalClockRotation; s.state = LEAVES; s.framesCounter = 0
        end

    elseif s.state == LEAVES
        # Fast count-up for leaves
        if s.leavesCounter < s.finalLeaves
            s.leavesCounter = min(s.leavesCounter + ceil(Int, s.finalLeaves / 90.0), s.finalLeaves)
        else
            s.state = KILLS
            s.framesCounter = 0
        end
        if IsKeyPressed(KEY_ENTER)
            s.leavesCounter = s.finalLeaves; s.state = KILLS; s.framesCounter = 0
        end

    elseif s.state == KILLS
        duration = 90.0
        if s.framesCounter <= duration
            s.scoreCounter = round(Int, linear_ease_in(s.framesCounter, 0, s.finalScore, duration))
        else
            s.scoreCounter = s.finalScore
            s.state = REPLAY
            s.framesCounter = 0
        end
        if IsKeyPressed(KEY_ENTER)
            s.scoreCounter = s.finalScore; s.state = REPLAY; s.framesCounter = 0
        end

    elseif s.state == REPLAY
        play_button_rect = Rectangle(game.screenWidth*0.871, game.screenHeight*0.096, 123, 123)
        if IsKeyPressed(KEY_ENTER) || (CheckCollisionPointRec(GetMousePosition(), play_button_rect) && IsMouseButtonPressed(MOUSE_LEFT_BUTTON))
            s.replaying = true
        end
        
        if s.replaying
            s.replayTimer += 1
            if s.replayTimer >= 30
                s.finishScreen = 1
            end
        end
    end
end

function draw_ending_screen(s::EndingScreen, game::Game)
    # Tiled background
    for x in 0:4, y in 0:2
        DrawTextureRec(game.atlas02, ending_background, Vector2(ending_background.width * x, ending_background.height * y), WHITE)
    end
    
    # Static frames and planks
    DrawTexturePro(game.atlas01, ending_plate_frame, Rectangle(game.screenWidth*0.042, game.screenHeight*0.606, 1052, 250), Vector2(0,0), 0, WHITE)
    DrawTexturePro(game.atlas01, ending_paint_back, Rectangle(game.screenWidth*0.133, game.screenHeight*0.097, 258, 305), Vector2(0,0), 0, WHITE)
    
    # Killer portrait
    killer_portraits = [ending_paint_koalafire, ending_paint_koalasnake, ending_paint_koaladingo, ending_paint_koalaowl, ending_paint_koalageneric, ending_paint_koalabee, ending_paint_koalaeagle]
    if game.killer in 0:6
        DrawTexturePro(game.atlas01, killer_portraits[game.killer+1], Rectangle(game.screenWidth*0.145, game.screenHeight*0.171, 219, 216), Vector2(0,0), 0, WHITE)
    end

    DrawTexturePro(game.atlas01, ending_paint_frame, Rectangle(game.screenWidth*0.102, game.screenHeight*0.035, 334, 393), Vector2(0,0), 0, WHITE)
    
    # Score Planks and Icons
    DrawTexturePro(game.atlas01, ending_score_planksmall, Rectangle(game.screenWidth*0.521, game.screenHeight*0.163, 389, 48), Vector2(0,0), 0, WHITE)
    DrawTexturePro(game.atlas01, ending_score_planklarge, Rectangle(game.screenWidth*0.415, game.screenHeight*0.303, 525, 48), Vector2(0,0), 0, WHITE)
    DrawTexturePro(game.atlas01, ending_score_planksmall, Rectangle(game.screenWidth*0.521, game.screenHeight*0.440, 389, 48), Vector2(0,0), 0, WHITE)
    DrawTexturePro(game.atlas01, ending_score_seasonicon, Rectangle(game.screenWidth*0.529, game.screenHeight*0.096, 135, 136), Vector2(0,0), 0, WHITE)
    DrawTexturePro(game.atlas01, ending_score_seasonneedle, Rectangle(game.screenWidth*0.579, game.screenHeight*0.189, 12, 45), Vector2(6, 45 * 0.9), s.clockRotation, WHITE)
    DrawTexturePro(game.atlas01, ending_score_leavesicon, Rectangle(game.screenWidth*0.421, game.screenHeight*0.228, 135, 130), Vector2(0,0), 0, WHITE)
    DrawTexturePro(game.atlas01, ending_score_enemyicon, Rectangle(game.screenWidth*0.538, game.screenHeight*0.414, 113, 91), Vector2(0,0), 0, WHITE)

    # Animated Counters
    DrawTextEx(game.font, lpad(s.seasonsCounter, 3, "0"), Vector2(game.screenWidth*0.73, game.screenHeight*0.14), game.font.baseSize, 1, WHITE)
    DrawTextEx(game.font, lpad(s.leavesCounter, 3, "0"), Vector2(game.screenWidth*0.73, game.screenHeight*0.29), game.font.baseSize, 1, WHITE)
    DrawTextEx(game.font, lpad(s.scoreCounter, 4, "0"), Vector2(game.screenWidth*0.715, game.screenHeight*0.426), game.font.baseSize, 1, WHITE)
    
    # Buttons
    play_button_rect = Rectangle(game.screenWidth*0.871, game.screenHeight*0.096, 123, 123)
    button_color = s.replaying || CheckCollisionPointRec(GetMousePosition(), play_button_rect) ? GOLD : WHITE
    DrawTexturePro(game.atlas01, ending_button_replay, play_button_rect, Vector2(0,0), 0, button_color)
    
    # Cause of death text
    killer_text = if game.killer == 0; "Kissed by fire"
                  elseif game.killer == 1; "Digested by a snake"
                  elseif game.killer == 2; "A dingo took your life"
                  elseif game.killer == 3; "Turned into an owl pellet"
                  elseif game.killer == 4; "LIFE KILLED YOU"
                  elseif game.killer == 5; "Allergic to bee stings"
                  elseif game.killer == 6; "Eaten by an eagle"
                  else ""
                  end
    DrawTextEx(game.font, killer_text, Vector2(game.screenWidth*0.13, game.screenHeight*0.78), game.font.baseSize/2.0, 1, WHITE)

    # Draw kill history icons
    head_sprites = [ending_plate_headsnake, ending_plate_headdingo, ending_plate_headowl, ending_plate_headbee, ending_plate_headeagle]
    for i in 1:game.killCounter
        kill_type = game.killHistory[i]
        if kill_type in 1:5
            sprite = head_sprites[kill_type]
            x_pos = game.screenWidth*0.448 + sprite.width * ((i-1)%10)
            y_pos = game.screenHeight*0.682 + (game.screenHeight*0.055) * ((i-1)÷10)
            DrawTextureRec(game.atlas01, sprite, Vector2(x_pos, y_pos), WHITE)
        end
    end
end

finish_ending_screen(s::EndingScreen) = s.finishScreen == 1