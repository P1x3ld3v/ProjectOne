package;

import flixel.FlxState;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.ui.FlxButton;

enum TileType {
    Red; Blue; Green; Black; Neutral;
}

class Player {
    public var sprite:FlxSprite;
    public var position:Int = 0;
    public var gems:Int = 0;
    public var checkpoint:Int = 0;
    public var color:Int;

    public function new(x:Float, y:Float, c:Int) {
        sprite = new FlxSprite(x, y);
        sprite.makeGraphic(16, 16, c);
        color = c;
    }
}

class PlayState extends FlxState {
    var board:Array<TileType>;
    var tiles:FlxGroup;
    var tileSize:Int = 32;

    var player1:Player;
    var player2:Player;
    var currentPlayer:Int = 1;

    var rollText:FlxText;
    var gemText:FlxText;
    var p1Text:FlxText;
    var p2Text:FlxText;
    var turnText:FlxText;

    var howToPlayBtn:FlxButton;
    var helpBg:FlxSprite;
    var helpPanel:FlxSprite;
    var helpBox:FlxText;
    var closeBtn:FlxButton;

    override public function create():Void {
        super.create();

        // --- Board ---
        board = [
            TileType.Neutral, TileType.Blue, TileType.Red, TileType.Green,
            TileType.Blue, TileType.Black, TileType.Red, TileType.Blue,
            TileType.Green, TileType.Red
        ];

        tiles = new FlxGroup();
        for (i in 0...board.length) {
            var tile = new FlxSprite(i * tileSize, 100);
            tile.makeGraphic(tileSize, tileSize, tileColor(board[i]));
            tiles.add(tile);
        }
        add(tiles);

        // --- Players ---
        player1 = new Player(0, 140, FlxColor.YELLOW);
        player2 = new Player(0, 170, FlxColor.CYAN);
        add(player1.sprite);
        add(player2.sprite);

        // --- HUD ---
        rollText = new FlxText(10, 10, 300, "Press SPACE to roll!");
        gemText  = new FlxText(10, 30, 300, "Gems: P1=0 | P2=0");
        add(rollText); 
        add(gemText);

        p1Text = new FlxText(400, 10, 200, "Player 1 : Gems 0");
        p2Text = new FlxText(400, 30, 200, "Player 2 : Gems 0");
        turnText = new FlxText(400, 50, 200, "Turn : Player 1");
        add(p1Text); 
        add(p2Text); 
        add(turnText);

        howToPlayBtn = new FlxButton(400, 80, "How to Play", showHelp);
        add(howToPlayBtn);

        // === Help overlay ===
        helpBg = new FlxSprite();
        helpBg.makeGraphic(FlxG.width, FlxG.height, FlxColor.fromRGB(0,0,0,200));
        helpBg.visible = false;
        add(helpBg);

        // Blue help panel (taller to cover goal line)
        helpPanel = new FlxSprite(FlxG.width/2 - 200, FlxG.height/2 - 150);
        helpPanel.makeGraphic(400, 340, FlxColor.fromRGB(25,40,70,230));
        helpPanel.visible = false;
        add(helpPanel);

        // Help text (clean, static)
        helpBox = new FlxText(FlxG.width/2 - 180, FlxG.height/2 - 135, 360,
            "HOW TO PLAY\n\n" +
            "1. Press SPACE to roll the dice.\n\n" +
            "2. Your token moves forward the number rolled.\n\n" +
            "3. Each tile color affects your gems:\n" +
            "   Red   – Lose 1 gem & move back\n" +
            "   Blue  – Gain gem(s)\n" +
            "   Green – Move ahead one extra space\n" +
            "   Black – Return to checkpoint\n\n" +
            "4. After rolling, it becomes the next player's turn.\n\n" +
            "Goal: Finish the game with the most gems!"
        );
        helpBox.setFormat(null, 14, FlxColor.WHITE, "left");
        helpBox.visible = false;
        add(helpBox);

        // --- Close button (static, centered below panel) ---
        closeBtn = new FlxButton(0, 0, "Close", hideHelp);
        closeBtn.x = helpPanel.x + (helpPanel.width / 2) - (closeBtn.width / 2);
        closeBtn.y = helpPanel.y + helpPanel.height + 10;
        closeBtn.visible = false;
        add(closeBtn);
    }

    override public function update(elapsed:Float):Void {
        super.update(elapsed);

        if (FlxG.keys.justPressed.ESCAPE)
        {
            trace("Pausing game, passing PlayState: " + this);
            openSubState (new PauseState()); // Updated for deprecated warning
        }
    
       
        if (FlxG.keys.justPressed.SPACE && !helpBg.visible) {
            var roll = FlxG.random.int(1, 6);

            
            rollText.text = "Player " + currentPlayer + " has rolled: " + roll;

            var current = (currentPlayer == 1) ? player1 : player2;
            current.position += roll;
            if (current.position >= board.length) current.position = board.length - 1;

            applyTileEffect(board[current.position], current);

            // Update gem counters
            p1Text.text = "Player 1 : Gems " + player1.gems;
            p2Text.text = "Player 2 : Gems " + player2.gems;
            gemText.text = "Gems: P1=" + player1.gems + " | P2=" + player2.gems;

            //  Switch turns and display whose turn it is next
            currentPlayer = (currentPlayer == 1 ? 2 : 1);
            turnText.text = "It's now Player " + currentPlayer + "'s turn!";
        }
                if (player1.position == board.length - 1 || player2.position == board.length - 1) {
    FlxG.switchState(new GameOverState());
}
    }

   
    function showHelp():Void {
        helpBg.visible = true;
        helpPanel.visible = true;
        helpBox.visible = true;
        closeBtn.visible = true;

        helpBg.alpha = helpPanel.alpha = helpBox.alpha = closeBtn.alpha = 1;
    }

    function hideHelp():Void {
        helpBg.visible = helpPanel.visible = helpBox.visible = closeBtn.visible = false;
    }

    // === Tile effects ===
    function applyTileEffect(tile:TileType, player:Player):Void {
        if (tile == TileType.Red) {
            player.position = Std.int(Math.max(0, player.position - 1));
            player.gems = Std.int(Math.max(0, player.gems - 1));
        } else if (tile == TileType.Blue) {
            player.gems += 1;
            if (player.position % 2 == 0) player.gems += 1;
        } else if (tile == TileType.Green) {
            player.position = Std.int(Math.min(board.length - 1, player.position + 1));
        } else if (tile == TileType.Black) {
            player.position = player.checkpoint;
            player.gems = Std.int(Math.max(0, player.gems - 2));
        }
        player.sprite.x = player.position * tileSize;
    }

    function tileColor(tile:TileType):Int {
        return switch(tile) {
            case Red: FlxColor.RED;
            case Blue: FlxColor.BLUE;
            case Green: FlxColor.GREEN;
            case Black: FlxColor.BLACK;
            case Neutral: FlxColor.GRAY;
        }
    }
}


