mutable struct TitleScreen
    finishScreen::Int
    framesCounter::Int
    
    # Animation values for the title text
    titleY1::Float32
    titleY2::Float32
    
    # Parallax scroll values
    scrollFront::Float32
    scrollMiddle::Float32
    scrollBack::Float32
    parallaxBackOffset::Int
    parallaxFrontOffset::Int
    
    # Koala animation
    koalaFrame::Int
    koalaFrameCounter::Int
end

function init_title_screen(game::Game)
    s = TitleScreen(
        0, 0,
        -100.0, 700.0, # Initial positions for title animation
        0.0, 0.0, 0.0,
        rand(10:100), rand(100:200),
        0, 0
    )
    
    # Set initial season and colors
    game.initSeason = SeasonState(rand(0:3))
    if game.initSeason == SUMMER
        game.color00 = Color(129, 172, 86, 255); game.color01 = Color(145, 165, 125, 255)
        game.color02 = Color(161, 130, 73, 255); game.color03 = Color(198, 103, 51, 255)
    elseif game.initSeason == FALL
        game.color00 = Color(242, 113, 62, 255); game.color01 = Color(190, 135, 114, 255)
        game.color02 = Color(144, 130, 101, 255); game.color03 = Color(214, 133, 58, 255)
    elseif game.initSeason == WINTER
        game.color00 = Color(130, 130, 181, 255); game.color01 = Color(145, 145, 166, 255)
        game.color02 = Color(104, 142, 144, 255); game.color03 = Color(57, 140, 173, 255)
    elseif game.initSeason == SPRING
        game.color00 = Color(196, 176, 49, 255); game.color01 = Color(178, 163, 67, 255)
        game.color02 = Color(133, 143, 90, 255); game.color03 = Color(133, 156, 42, 255)
    end
    
    game.rainChance = rand(0:100)

    return s
end

function update_title_screen!(s::TitleScreen)
    s.framesCounter += 1
    
    # Update parallax scrolling
    scrollSpeed = 0.4
    s.scrollFront -= scrollSpeed
    s.scrollMiddle -= scrollSpeed * 0.75
    s.scrollBack -= scrollSpeed * 0.5
    
    if s.scrollFront <= -1280 s.scrollFront = 0 end
    if s.scrollMiddle <= -1280 s.scrollMiddle = 0 end
    if s.scrollBack <= -1280 s.scrollBack = 0 end
    
    # Animate koala on menu
    s.koalaFrameCounter += 1
    if s.koalaFrameCounter >= 40
        s.koalaFrame = (s.koalaFrame + 1) % 2
        s.koalaFrameCounter = 0
    end

    # Animate title text
    MAX_DURATION = 120
    if s.framesCounter < MAX_DURATION
        s.titleY1 = bounce_ease_out(s.framesCounter, -100.0, 200.0, MAX_DURATION)
        s.titleY2 = bounce_ease_out(s.framesCounter, 700.0, -380.0, MAX_DURATION)
    end

    if (IsKeyPressed(KEY_ENTER) && s.framesCounter >= MAX_DURATION)
        s.finishScreen = 2 # Go to Gameplay
    end
end

function draw_title_screen(s::TitleScreen, game::Game)
    BeginShaderMode(game.colorBlend)
        DrawTexturePro(game.atlas02, gameplay_background, Rectangle(0,0,1280,720), Vector2(0,0), 0, game.color02)

        # Draw Parallax Layers
        draw_parallax_back(s, game)
        draw_parallax_middle(s, game)
        draw_parallax_front(s, game)

        # Draw static trees
        for i in 1:5
            DrawTexturePro(game.atlas02, gameplay_props_tree, Rectangle(150 + 200*(i-1), 0, 43, 720), Vector2(0,0), 0, game.color03)
        end
    EndShaderMode()

    # Draw koala animation
    koala_sprite = Rectangle(gameplay_koala_menu.x + (gameplay_koala_menu.width/2) * s.koalaFrame, gameplay_koala_menu.y, gameplay_koala_menu.width/2, gameplay_koala_menu.height)
    DrawTextureRec(game.atlas01, koala_sprite, Vector2(350 - 35, 100 - 40), WHITE)

    BeginShaderMode(game.colorBlend)
        DrawTexturePro(game.atlas02, gameplay_back_ground00, Rectangle(0, 637, 1280, 154), Vector2(0,0), 0, game.color00)
    EndShaderMode()
    
    # Draw animated title
    DrawTexturePro(game.atlas01, Rectangle(title_titletext.x, title_titletext.y, 512, 230), 
                   Rectangle(game.screenWidth/2 - 512/2, s.titleY1, 512, 235), Vector2(0,0), 0, WHITE)
    DrawTexturePro(game.atlas01, Rectangle(title_titletext.x, title_titletext.y + 232, 512, 116), 
                   Rectangle(game.screenWidth/2 - 512/2, s.titleY2, 512, 116), Vector2(0,0), 0, WHITE)

    # Draw "Press to play" text
    if (s.framesCounter ÷ 60) % 2 == 1 && s.framesCounter >= 120
        font_size = MeasureTextEx(game.font, "Press to play", game.font.baseSize, 2)
        DrawTextEx(game.font, "Press to play", 
            Vector2(game.screenWidth/2 - font_size.x/2, game.screenHeight/2 + font_size.y*2), 
            game.font.baseSize, 2, Color(247, 239, 209, 255))
    end
end

finish_title_screen(s::TitleScreen) = s.finishScreen

# --- Parallax Drawing Functions ---

function draw_parallax_layer(s::TitleScreen, game::Game, scroll::Float32, offset::Int, color::Color, layer::Int)
    tree_sprites = [
        gameplay_back_tree01_layer01, gameplay_back_tree02_layer01, gameplay_back_tree03_layer01, gameplay_back_tree04_layer01,
        gameplay_back_tree05_layer01, gameplay_back_tree06_layer01, gameplay_back_tree07_layer01, gameplay_back_tree08_layer01
    ]
    if layer == 2
        tree_sprites = [
            gameplay_back_tree01_layer02, gameplay_back_tree02_layer02, gameplay_back_tree03_layer02, gameplay_back_tree04_layer02,
            gameplay_back_tree05_layer02, gameplay_back_tree06_layer02, gameplay_back_tree07_layer02, gameplay_back_tree08_layer02
        ]
    elseif layer == 3
        tree_sprites = [
            gameplay_back_tree01_layer03, gameplay_back_tree02_layer03, gameplay_back_tree03_layer03, gameplay_back_tree04_layer03,
            gameplay_back_tree05_layer03, gameplay_back_tree06_layer03, gameplay_back_tree07_layer03, gameplay_back_tree08_layer03
        ]
    end

    for i in 0:7
        DrawTexturePro(game.atlas02, tree_sprites[i+1], Rectangle(scroll + offset + 140*i, 60, tree_sprites[i+1].width*2, tree_sprites[i+1].height*2), Vector2(0,0), 0, color)
        DrawTexturePro(game.atlas02, tree_sprites[i+1], Rectangle(scroll + offset + game.screenWidth + 140*i, 60, tree_sprites[i+1].width*2, tree_sprites[i+1].height*2), Vector2(0,0), 0, color)
    end
end

function draw_parallax_front(s::TitleScreen, game::Game)
    draw_parallax_layer(s, game, s.scrollFront, s.parallaxFrontOffset, game.color02, 1)
    DrawTexturePro(game.atlas02, gameplay_back_ground01, Rectangle(s.scrollFront, 559, 1280, 154), Vector2(0,0), 0, game.color01)
    DrawTexturePro(game.atlas02, gameplay_back_ground01, Rectangle(s.scrollFront + game.screenWidth, 559, 1280, 154), Vector2(0,0), 0, game.color01)
end

function draw_parallax_middle(s::TitleScreen, game::Game)
    draw_parallax_layer(s, game, s.scrollMiddle, 0, game.color02, 2)
    DrawTexturePro(game.atlas02, gameplay_back_ground02, Rectangle(s.scrollMiddle, 509, 1280, 154), Vector2(0,0), 0, game.color01)
    DrawTexturePro(game.atlas02, gameplay_back_ground02, Rectangle(s.scrollMiddle + game.screenWidth, 509, 1280, 154), Vector2(0,0), 0, game.color01)
end

function draw_parallax_back(s::TitleScreen, game::Game)
    draw_parallax_layer(s, game, s.scrollBack, s.parallaxBackOffset, game.color02, 3)
    DrawTexturePro(game.atlas02, gameplay_back_ground03, Rectangle(s.scrollBack, 469, 1280, 154), Vector2(0,0), 0, game.color01)
    DrawTexturePro(game.atlas02, gameplay_back_ground03, Rectangle(s.scrollBack + game.screenWidth, 469, 1280, 154), Vector2(0,0), 0, game.color01)
end