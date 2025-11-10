using RaylibWrapper
using Printf

# --- Global Constants and Types ---
const SCREEN_WIDTH = 800
const SCREEN_HEIGHT = 450
const EMOJI_PER_WIDTH = 8
const EMOJI_PER_HEIGHT = 4
const TOTAL_EMOJIS = EMOJI_PER_WIDTH * EMOJI_PER_HEIGHT

mutable struct EmojiInfo
    index::Int      # Index inside `emojiCodepoints` vector
    message::Int    # Message index
    color::Color    # Emoji color
end

# --- Global Variables ---
const emoji_array = [EmojiInfo(0,0,BLACK) for _ in 1:TOTAL_EMOJIS]
hovered_idx = -1
selected_idx = -1

# String containing 180 emoji codepoints, which we will split into a vector
const emoji_raw_string = "\xf0\x9f\x8c\x80\x00\xf0\x9f\x98\x80\x00\xf0\x9f\x98\x82\x00\xf0\x9f\xa4\xa3\x00\xf0\x9f\x98\x83\x00\xf0\x9f\x98\x86\x00\xf0\x9f\x98\x89\x00\xf0\x9f\x98\x8b\x00\xf0\x9f\x98\x8e\x00\xf0\x9f\x98\x8d\x00\xf0\x9f\x98\x98\x00\xf0\x9f\x98\x97\x00\xf0\x9f\x98\x99\x00\xf0\x9f\x98\x9a\x00\xf0\x9f\x99\x82\x00\xf0\x9f\xa4\x97\x00\xf0\x9f\xa4\xa9\x00\xf0\x9f\xa4\x94\x00\xf0\x9f\xa4\xa8\x00\xf0\x9f\x98\x90\x00\xf0\x9f\x98\x91\x00\xf0\x9f\x98\xb6\x00\xf0\x9f\x99\x84\x00\xf0\x9f\x98\x8f\x00\xf0\x9f\x98\xa3\x00\xf0\x9f\x98\xa5\x00\xf0\x9f\x98\xae\x00\xf0\x9f\xa4\x90\x00\xf0\x9f\x98\xaf\x00\xf0\x9f\x98\xaa\x00\xf0\x9f\x98\xab\x00\xf0\x9f\x98\xb4\x00\xf0\x9f\x98\x8c\x00\xf0\x9f\x98\x9b\x00\xf0\x9f\x98\x9d\x00\xf0\x9f\xa4\xa4\x00\xf0\x9f\x98\x92\x00\xf0\x9f\x98\x95\x00\xf0\x9f\x99\x83\x00\xf0\x9f\xa4\x91\x00\xf0\x9f\x98\xb2\x00\xf0\x9f\x99\x81\x00\xf0\x9f\x98\x96\x00\xf0\x9f\x98\x9e\x00\xf0\x9f\x98\x9f\x00\xf0\x9f\x98\xa4\x00\xf0\x9f\x98\xa2\x00\xf0\x9f\x98\xad\x00\xf0\x9f\x98\xa6\x00\xf0\x9f\x98\xa9\x00\xf0\x9f\xa4\xaf\x00\xf0\x9f\x98\xac\x00\xf0\x9f\x98\xb0\x00\xf0\x9f\x98\xb1\x00\xf0\x9f\x98\xb3\x00\xf0\x9f\xa4\xaa\x00\xf0\x9f\x98\xb5\x00\xf0\x9f\x98\xa1\x00\xf0\x9f\x98\xa0\x00\xf0\x9f\xa4\xac\x00\xf0\x9f\x98\xb7\x00\xf0\x9f\xa4\x92\x00\xf0\x9f\xa4\x95\x00\xf0\x9f\xa4\xa2\x00\xf0\x9f\xa4\xae\x00\xf0\x9f\xa4\xa7\x00\xf0\x9f\x98\x87\x00\xf0\x9f\xa4\xa0\x00\xf0\x9f\xa4\xab\x00\xf0\x9f\xa4\xad\x00\xf0\x9f\xa7\x90\x00\xf0\x9f\xa4\x93\x00\xf0\x9f\x98\x88\x00\xf0\x9f\x91\xbf\x00\xf0\x9f\x91\xb9\x00\xf0\x9f\x91\xba\x00\xf0\x9f\x92\x80\x00\xf0\x9f\x91\xbb\x00\xf0\x9f\x91\xbd\x00\xf0\x9f\x91\xbe\x00\xf0\x9f\xa4\x96\x00\xf0\x9f\x92\xa9\x00\xf0\x9f\x98\xba\x00\xf0\x9f\x98\xb8\x00\xf0\x9f\x98\xb9\x00\xf0\x9f\x98\xbb\x00\xf0\x9f\x98\xbd\x00\xf0\x9f\x99\x80\x00\xf0\x9f\x98\xbf\x00\xf0\x9f\x8c\xbe\x00\xf0\x9f\x8c\xbf\x00\xf0\x9f\x8d\x80\x00\xf0\x9f\x8d\x83\x00\xf0\x9f\x8d\x87\x00\xf0\x9f\x8d\x93\x00\xf0\x9f\xa5\x9d\x00\xf0\x9f\x8d\x85\x00\xf0\x9f\xa5\xa5\x00\xf0\x9f\xa5\x91\x00\xf0\x9f\x8d\x86\x00\xf0\x9f\xa5\x94\x00\xf0\x9f\xa5\x95\x00\xf0\x9f\x8c\xbd\x00\xf0\x9f\x8c\xb6\x00\xf0\x9f\xa5\x92\x00\xf0\x9f\xa5\xa6\x00\xf0\x9f\x8d\x84\x00\xf0\x9f\xa5\x9c\x00\xf0\x9f\x8c\xb0\x00\xf0\x9f\x8d\x9e\x00\xf0\x9f\xa5\x90\x00\xf0\x9f\xa5\x96\x00\xf0\x9f\xa5\xa8\x00\xf0\x9f\xa5\x9e\x00\xf0\x9f\xa7\x80\x00\xf0\x9f\x8d\x96\x00\xf0\x9f\x8d\x97\x00\xf0\x9f\xa5\xa9\x00\xf0\x9f\xa5\x93\x00\xf0\x9f\x8d\x94\x00\xf0\x9f\x8d\x9f\x00\xf0\x9f\x8d\x95\x00\xf0\x9f\x8c\xad\x00\xf0\x9f\xa5\xaa\x00\xf0\x9f\x8c\xae\x00\xf0\x9f\x8c\xaf\x00\xf0\x9f\xa5\x99\x00\xf0\x9f\xa5\x9a\x00\xf0\x9f\x8d\xb3\x00\xf0\x9f\xa5\x98\x00\xf0\x9f\x8d\xb2\x00\xf0\x9f\xa5\xa3\x00\xf0\x9f\xa5\x97\x00\xf0\x9f\x8d\xbf\x00\xf0\x9f\xa5\xab\x00\xf0\x9f\x8d\xb1\x00\xf0\x9f\x8d\x98\x00\xf0\x9f\x8d\x9d\x00\xf0\x9f\x8d\xa0\x00\xf0\x9f\x8d\xa2\x00\xf0\x9f\x8d\xa5\x00\xf0\x9f\x8d\xa1\x00\xf0\x9f\xa5\x9f\x00\xf0\x9f\xa5\xa1\x00\xf0\x9f\x8d\xa6\x00\xf0\x9f\x8d\xaa\x00\xf0\x9f\x8e\x82\x00\xf0\x9f\x8d\xb0\x00\xf0\x9f\xa5\xa7\x00\xf0\x9f\x8d\xab\x00\xf0\x9f\x8d\xaf\x00\xf0\x9f\x8d\xbc\x00\xf0\x9f\xa5\x9b\x00\xf0\x9f\x8d\xb5\x00\xf0\x9f\x8d\xb6\x00\xf0\x9f\x8d\xbe\x00\xf0\x9f\x8d\xb7\x00\xf0\x9f\x8d\xbb\x00\xf0\x9f\xa5\x82\x00\xf0\x9f\xa5\x83\x00\xf0\x9f\xa5\xa4\x00\xf0\x9f\xa5\xa2\x00\xf0\x9f\x91\x81\x00\xf0\x9f\x91\x85\x00\xf0\x9f\x91\x84\x00\xf0\x9f\x92\x8b\x00\xf0\x9f\x92\x98\x00\xf0\x9f\x92\x93\x00\xf0\x9f\x92\x97\x00\xf0\x9f\x92\x99\x00\xf0\x9f\x92\x9b\x00\xf0\x9f\xa7\xa1\x00\xf0\x9f\x92\x9c\x00\xf0\x9f\x96\xa4\x00\xf0\x9f\x92\x9d\x00\xf0\x9f\x92\x9f\x00\xf0\x9f\x92\x8c\x00\xf0\x9f\x92\xa4\x00\xf0\x9f\x92\xa2\x00\xf0\x9f\x92\xa3\x00"
const emoji_codepoints = split(emoji_raw_string, '\0')

# Array of messages in different languages
const messages = [
    (text="Falsches Üben von Xylophonmusik quält jeden größeren Zwerg", language="German"),
    (text="Beiß nicht in die Hand, die dich füttert.", language="German"),
    (text="Außerordentliche Übel erfordern außerordentliche Mittel.", language="German"),
    (text="Ճիշտ սնվելը կերպարի կառուցվածքի գրավականն է", language="Armenian"),
    (text="Երբ որ կացինը եկավ անտառ, ծառերն ասացին... «Փոտը մերոնցից է:»", language="Armenian"),
    (text="Գարունը գարնան, ձյունը ձմռան", language="Armenian"),
    (text="Jeżu klątw, spłódź Finom część gry hanb!", language="Polish"),
    (text="Dobrymi chęciami jest piekło wybrukowane.", language="Polish"),
    (text="Îți mulțumesc că ai ales raylib.\nȘi sper să ai o zi bună!", language="Romanian"),
    (text="Эх, чужак, общий съём цен шляп (юфть) вдрызг!", language="Russian"),
    (text="Я люблю raylib!", language="Russian"),
    (text="Молчи, скрывайся и таи\nИ чувства и мечты свои –\nПускай в душевной глубине\nИ всходят и зайдут оне\nКак звезды ясные в ночи–\nЛюбуйся ими – и молчи.", language="Russian"),
    (text="Voix ambiguë d’un cœur qui au zéphyr préfère les jattes de kiwi", language="French"),
    (text="Benjamín pidió una bebida de kiwi y fresa; Noé, sin vergüenza, la más exquisita champaña del menú.", language="Spanish"),
    (text="Ταχίστη αλώπηξ βαφής ψημένη γη, δρασκελίζει υπέρ νωθρού κυνός", language="Greek"),
    (text="Η καλύτερη άμυνα είναι η επίθεση.", language="Greek"),
    (text="Χρόνια και ζαμάνια!", language="Greek"),
    (text="Πώς τα πας σήμερα;", language="Greek"),
    (text="我能吞下玻璃而不伤身体。", language="Chinese"),
    (text="你吃了吗？", language="Chinese"),
    (text="不作不死。", language="Chinese"),
    (text="最近好吗？", language="Chinese"),
    (text="塞翁失马，焉知非福。", language="Chinese"),
    (text="千军易得, 一将难求", language="Chinese"),
    (text="万事开头难。", language="Chinese"),
    (text="风无常顺，兵无常胜。", language="Chinese"),
    (text="活到老，学到老。", language="Chinese"),
    (text="一言既出，驷马难追。", language="Chinese"),
    (text="路遥知马力，日久见人心", language="Chinese"),
    (text="有理走遍天下，无理寸步难行。", language="Chinese"),
    (text="猿も木から落ちる", language="Japanese"),
    (text="亀の甲より年の功", language="Japanese"),
    (text="うらやまし　思ひ切る時　猫の恋", language="Japanese"),
    (text="虎穴に入らずんば虎子を得ず。", language="Japanese"),
    (text="二兎を追う者は一兎をも得ず。", language="Japanese"),
    (text="馬鹿は死ななきゃ治らない。", language="Japanese"),
    (text="枯野路に　影かさなりて　わかれけり", language="Japanese"),
    (text="繰り返し麦の畝縫ふ胡蝶哉", language="Japanese"),
    (text="아득한 바다 위에 갈매기 두엇 날아 돈다.\n너훌너훌 시를 쓴다. 모르는 나라 글자다.\n넓따란 하늘 복판에 나도 같이 시를 쓴다.", language="Korean"),
    (text="제 눈에 안경이다", language="Korean"),
    (text="꿩 먹고 알 먹는다", language="Korean"),
    (text="로마는 하루아침에 이루어진 것이 아니다", language="Korean"),
    (text="고생 끝에 낙이 온다", language="Korean"),
    (text="개천에서 용 난다", language="Korean"),
    (text="안녕하세요?", language="Korean"),
    (text="만나서 반갑습니다", language="Korean"),
    (text="한국말 하실 줄 아세요?", language="Korean"),
]

#--------------------------------------------------------------------------------------
# Helper Function: RandomizeEmoji
#--------------------------------------------------------------------------------------
"Fills the emoji array with random emoji"
function RandomizeEmoji!()
    global hovered_idx, selected_idx, emoji_array
    hovered_idx = -1
    selected_idx = -1
    start = GetRandomValue(45, 360)

    for i in 1:TOTAL_EMOJIS
        emoji_array[i].index = GetRandomValue(1, length(emoji_codepoints)-1)
        emoji_array[i].color = Fade(ColorFromHSV(Cfloat((start * i) % 360), 0.6f0, 0.85f0), 0.8f0)
        emoji_array[i].message = GetRandomValue(1, length(messages))
    end
end

#--------------------------------------------------------------------------------------
# Helper Function: DrawTextBoxed (ported from C)
#--------------------------------------------------------------------------------------
"Draw text using font inside rectangle limits"
function DrawTextBoxed(font::Font, text::String, rec::Rectangle, fontSize::Real, spacing::Real, wordWrap::Bool, tint::Color)
    DrawTextBoxedSelectable(font, text, rec, Cfloat(fontSize), Cfloat(spacing), wordWrap, tint, 0, 0, WHITE, WHITE)
end

"Draw text using font inside rectangle limits with support for text selection"
function DrawTextBoxedSelectable(font::Font, text_str::String, rec::Rectangle, fontSize::Cfloat, spacing::Cfloat, wordWrap::Bool, tint::Color, selectStart::Integer, selectLength::Integer, selectTint::Color, selectBackTint::Color)
    
    text = collect(text_str) # Convert string to an array of characters for easier indexing
    len = length(text)
    
    textOffsetY = 0.0f0
    textOffsetX = 0.0f0

    scaleFactor = fontSize / font.baseSize

    # Word/character wrapping variables
    MEASURE_STATE = 0
    DRAW_STATE = 1
    state = wordWrap ? MEASURE_STATE : DRAW_STATE

    startLine = 1       # Julia is 1-indexed
    endLine = -1
    lastk = -1

    k = 1 # Character index
    while k <= len
        codepoint = text[k]
        index = GetGlyphIndex(font, Int32(codepoint))

        glyphWidth = 0.0f0
        if codepoint != '\n'
            glyphInfo = unsafe_load(font.glyphs, index)
            recInfo = unsafe_load(font.recs, index)
            
            glyphWidth = (glyphInfo.advanceX == 0) ? recInfo.width * scaleFactor : glyphInfo.advanceX * scaleFactor
            if k + 1 <= len
                glyphWidth += spacing
            end
        end

        if state == MEASURE_STATE
            if codepoint == ' ' || codepoint == '\t' || codepoint == '\n'
                endLine = k
            end

            if (textOffsetX + glyphWidth) > rec.width
                endLine = (endLine < 1) ? k : endLine
                if k == endLine endLine -= 1 end
                if (startLine) == endLine endLine = k - 1 end

                state = DRAW_STATE
            elseif (k == len)
                endLine = k
                state = DRAW_STATE
            elseif codepoint == '\n'
                state = DRAW_STATE
            end

            if state == DRAW_STATE
                textOffsetX = 0.0f0
                k = startLine - 1 # Will be incremented to startLine at end of loop
                glyphWidth = 0.0f0
            end
        else # DRAW_STATE
            if codepoint == '\n'
                if !wordWrap
                    textOffsetY += (font.baseSize + font.baseSize / 2) * scaleFactor
                    textOffsetX = 0.0f0
                end
            else
                if !wordWrap && (textOffsetX + glyphWidth > rec.width)
                    textOffsetY += (font.baseSize + font.baseSize / 2) * scaleFactor
                    textOffsetX = 0.0f0
                end

                if (textOffsetY + font.baseSize * scaleFactor) > rec.height
                    break
                end

                isGlyphSelected = (selectStart >= 0) && (k >= selectStart) && (k < (selectStart + selectLength))

                if isGlyphSelected
                    bg_rec = Rectangle(rec.x + textOffsetX - 1, rec.y + textOffsetY, glyphWidth, Cfloat(font.baseSize * scaleFactor))
                    DrawRectangleRec(bg_rec, selectBackTint)
                end

                if codepoint != ' ' && codepoint != '\t'
                    pos = Vector2(rec.x + textOffsetX, rec.y + textOffsetY)
                    DrawTextCodepoint(font, Int32(codepoint), pos, fontSize, isGlyphSelected ? selectTint : tint)
                end
            end

            if wordWrap && k == endLine
                textOffsetY += (font.baseSize + font.baseSize / 2) * scaleFactor
                textOffsetX = 0.0f0
                startLine = endLine + 1
                endLine = -1
                glyphWidth = 0.0f0
                
                state = MEASURE_STATE
            end
        end
        
        textOffsetX += glyphWidth
        k += 1
    end
end


#------------------------------------------------------------------------------------
# Program main entry point
#------------------------------------------------------------------------------------
function main()
    # Initialization
    #--------------------------------------------------------------------------------------
    SetConfigFlags(FLAG_MSAA_4X_HINT | FLAG_VSYNC_HINT)
    InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "raylib [text] example - unicode emojis")

    resource_dir = joinpath(dirname(@__FILE__), "resources")
    fontDefault = LoadFont(joinpath(resource_dir, "dejavu.fnt"))
    fontAsian = LoadFont(joinpath(resource_dir, "noto_cjk.fnt"))
    fontEmoji = LoadFont(joinpath(resource_dir, "symbola.fnt"))

    hoveredPos = Vector2(0.0f0, 0.0f0)
    selectedPos = Vector2(0.0f0, 0.0f0)

    RandomizeEmoji!()
    SetTargetFPS(60)
    #--------------------------------------------------------------------------------------

    # Main loop
    while !WindowShouldClose()
        # Update
        #----------------------------------------------------------------------------------
        global hovered_idx, selected_idx, hoveredPos, selectedPos
        
        if IsKeyPressed(KEY_SPACE) RandomizeEmoji!() end

        if IsMouseButtonPressed(MOUSE_BUTTON_LEFT) && (hovered_idx != -1) && (hovered_idx != selected_idx)
            selected_idx = hovered_idx
            selectedPos = hoveredPos
        end

        mouse = GetMousePosition()
        position = Vector2(28.8f0, 10.0f0)
        hovered_idx = -1
        #----------------------------------------------------------------------------------

        # Draw
        #----------------------------------------------------------------------------------
        BeginDrawing()
            ClearBackground(RAYWHITE)

            # --- Draw random emojis in the background ---
            for i in 1:TOTAL_EMOJIS
                txt = emoji_codepoints[emoji_array[i].index]
                emojiRect = Rectangle(position.x, position.y, fontEmoji.baseSize, fontEmoji.baseSize)

                color = (selected_idx == i) ? emoji_array[i].color : Fade(LIGHTGRAY, 0.4f0)
                
                if CheckCollisionPointRec(mouse, emojiRect)
                    color = emoji_array[i].color
                    hovered_idx = i
                    hoveredPos = position
                end
                
                DrawTextEx(fontEmoji, txt, position, fontEmoji.baseSize, 1.0f0, color)

                if i % EMOJI_PER_WIDTH == 0
                    position.y += fontEmoji.baseSize + 24.25f0
                    position.x = 28.8f0
                else
                    position.x += fontEmoji.baseSize + 28.8f0
                end
            end

            # --- Draw the message when an emoji is selected ---
            if selected_idx != -1
                message_idx = emoji_array[selected_idx].message
                message_info = messages[message_idx]
                
                horizontalPadding, verticalPadding = 20, 30
                
                font = if message_info.language in ("Chinese", "Korean", "Japanese")
                    fontAsian
                else
                    fontDefault
                end

                sz = MeasureTextEx(font, message_info.text, font.baseSize, 1.0f0)
                if sz.x > 300 sz.y *= sz.x / 300; sz.x = 300 end
                if sz.x < 160 sz.x = 160 end
                
                msgRect = Rectangle(selectedPos.x - 38.8f0, selectedPos.y, 2*horizontalPadding + sz.x, 2*verticalPadding + sz.y)
                msgRect = Rectangle(msgRect.x, msgRect.y - msgRect.height, msgRect.width, msgRect.height)

                # Bubble triangle points
                a = Vector2(selectedPos.x, msgRect.y + msgRect.height)
                b = Vector2(a.x + 8, a.y + 10)
                c = Vector2(a.x + 10, a.y)

                # Adjust if outside screen
                if msgRect.x < 10 msgRect = Rectangle(msgRect.x + 28, msgRect.y, msgRect.width, msgRect.height) end
                if msgRect.y < 10
                    msgRect = Rectangle(msgRect.x, selectedPos.y + 84, msgRect.width, msgRect.height)
                    a = Vector2(a.x, msgRect.y)
                    c = Vector2(c.x, a.y)
                    b = Vector2(b.x, a.y - 10)
                    a, b = b, a # Swap points
                end
                if msgRect.x + msgRect.width > SCREEN_WIDTH
                    msgRect = Rectangle(msgRect.x - ((msgRect.x + msgRect.width) - SCREEN_WIDTH + 10), msgRect.y, msgRect.width, msgRect.height)
                end
                
                DrawRectangleRec(msgRect, emoji_array[selected_idx].color)
                DrawTriangle(a, b, c, emoji_array[selected_idx].color)

                textRect = Rectangle(msgRect.x + horizontalPadding/2, msgRect.y + verticalPadding/2, msgRect.width - horizontalPadding, msgRect.height)
                DrawTextBoxed(font, message_info.text, textRect, font.baseSize, 1.0, true, WHITE)

                info_text = @sprintf("%s %d characters %i bytes", message_info.language, length(message_info.text), sizeof(message_info.text))
                sz_info = MeasureTextEx(GetFontDefault(), info_text, 10, 1.0)
                DrawText(info_text, round(Int, textRect.x + textRect.width - sz_info.x), round(Int, msgRect.y + msgRect.height - sz_info.y - 2), 10, RAYWHITE)
            end

            DrawText("These emojis have something to tell you, click each to find out!", (SCREEN_WIDTH - 650)÷2, SCREEN_HEIGHT - 40, 20, GRAY)
            DrawText("Each emoji is a unicode character from a font, not a texture... Press [SPACEBAR] to refresh", (SCREEN_WIDTH - 484)÷2, SCREEN_HEIGHT - 16, 10, GRAY)
        EndDrawing()
        #----------------------------------------------------------------------------------
    end

    # De-Initialization
    #--------------------------------------------------------------------------------------
    UnloadFont(fontDefault)
    UnloadFont(fontAsian)
    UnloadFont(fontEmoji)
    CloseWindow()
    #--------------------------------------------------------------------------------------
end

# Run the main function
main()