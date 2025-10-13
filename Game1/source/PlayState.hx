package;

import flixel.FlxState;
import flixel.FlxG;
import flixel.text.FlxText;
import flixel.group.FlxGroup;
import flixel.util.FlxColor;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.util.FlxTimer;
import flixel.FlxSprite;

// Tile types.
enum TileType { Red; Blue; Green; Black; Neutral; }

// Main game state.
class PlayState extends FlxState {
    var board:Array<TileType>;
    var tilePositions:Array<{x:Float, y:Float}>;
    var tiles:FlxGroup;

    var tileSize:Int = 64;
    var boardWidth:Int = 6;

    var player1:Player;
    var player2:Player;
    var currentPlayer:Int = 1;
    var moving:Bool = false;

    // UI elements.
    var rollText:FlxText;
    var p1Text:FlxText;
    var p2Text:FlxText;
    var turnText:FlxText;
    var rollOverlay:FlxText;
    var diceSprite:FlxSprite;

    override public function create():Void {
        super.create();
        FlxG.cameras.bgColor = FlxColor.BLACK;

        board = [];
        tilePositions = [];

        // Build the board with controlled random distribution.
        var totalTiles = boardWidth * 4 - 4;

        // Always one black tile.
        var numBlack = 1;

        // Weighted mix of tiles.
        var numGray = Std.int(totalTiles * 0.40);
        var numRed = Std.int(totalTiles * 0.15);
        var numGreen = numRed + FlxG.random.int(2, 4); // Always more green than red.
        var numBlue = Std.int(totalTiles * 0.10);

        // Ensure at least 2 blue tiles.
        if (numBlue < 2) numBlue = 2;

        // Adjust grays to fill remaining spots.
        var used = numRed + numGreen + numBlue + numBlack;
        numGray = totalTiles - used;

        // Build tile pool.
        var pool:Array<TileType> = [];
        for (i in 0...numGray) pool.push(TileType.Neutral);
        for (i in 0...numGreen) pool.push(TileType.Green);
        for (i in 0...numRed) pool.push(TileType.Red);
        for (i in 0...numBlue) pool.push(TileType.Blue);

        // Shuffle and insert one black tile at a random spot.
        FlxG.random.shuffle(pool);
        var insertIndex = FlxG.random.int(0, pool.length);
        pool.insert(insertIndex, TileType.Black);
        board = pool;

        tiles = new FlxGroup();
        createSquareBoard();
        add(tiles);

        // Create players.
        var start = centerPos(0);
        player1 = new Player(start.x, start.y, tileSize);
        player2 = new Player(start.x, start.y, tileSize);
        player1.x -= player1.width / 2;
        player1.y -= player1.height / 2;
        player2.x -= player2.width / 2;
        player2.y -= player2.height / 2 - 8;
        add(player1);
        add(player2);

        // Create HUD.
        rollText = new FlxText(0, 10, FlxG.width, "Press SPACE to Roll!");
        rollText.setFormat(null, 28, FlxColor.YELLOW, "center");
        add(rollText);

        var centerY = FlxG.height / 2;
        turnText = new FlxText(0, centerY - 110, FlxG.width, "Turn : Player 1");
        turnText.setFormat(null, 22, FlxColor.WHITE, "center");
        add(turnText);

        rollOverlay = new FlxText(0, centerY - 55, FlxG.width, "");
        rollOverlay.visible = false;
        add(rollOverlay);

        p1Text = new FlxText(0, centerY + 60, FlxG.width, "Player 1 : Gems 0");
        p1Text.setFormat(null, 18, FlxColor.LIME, "center");
        add(p1Text);

        p2Text = new FlxText(0, centerY + 85, FlxG.width, "Player 2 : Gems 0");
        p2Text.setFormat(null, 18, FlxColor.CYAN, "center");
        add(p2Text);
    }

    override public function update(elapsed:Float):Void {
        super.update(elapsed);
        if (!moving && FlxG.keys.justPressed.SPACE) showDiceRoll();

        if(FlxG.keys.justPressed.ESCAPE) openSubState (new PauseState());

    }

    // Displays dice roll animation.
    function showDiceRoll():Void {
        if (diceSprite != null && diceSprite.exists) remove(diceSprite, true);

        diceSprite = new FlxSprite(FlxG.width / 2 - 32, FlxG.height / 2 - 32);
        diceSprite.loadGraphic("assets/images/diceOne.png");
        diceSprite.setGraphicSize(64, 64);
        diceSprite.updateHitbox();
        add(diceSprite);


        var finalRoll = FlxG.random.int(1, 6);
        var count = 0;

        function flicker():Void {
            var tempRoll = FlxG.random.int(1, 6);
            diceSprite.loadGraphic("assets/images/dice" + getDiceName(tempRoll) + ".png");
            count++;

            if (count > 10) {
                      FlxG.sound.play("sounds/Rolledbig.ogg");

                diceSprite.loadGraphic("assets/images/dice" + getDiceName(finalRoll) + ".png");

                FlxTween.tween(diceSprite.scale, {x: 1.3, y: 1.3}, 0.2, {
                    ease: FlxEase.quadOut,
                    onComplete: function(_) FlxTween.tween(diceSprite.scale, {x: 1, y: 1}, 0.2)
                });

                new FlxTimer().start(0.8, function(_) {
                    remove(diceSprite, true);
                    rollText.text = "Player " + currentPlayer + " rolled a " + finalRoll;
                    movePlayerSteps(finalRoll);
                });
            } else new FlxTimer().start(0.1, function(_) flicker());
        }
        FlxG.sound.play("sounds/DiceRoll.ogg");

        flicker();
    }

    // Returns dice sprite file name suffix.
    function getDiceName(num:Int):String {
        return switch (num) {
            case 1: "One";
            case 2: "Two";
            case 3: "Three";
            case 4: "Four";
            case 5: "Five";
            case 6: "Six";
            default: "One";
        }
    }

    // Draws the square board.
    function createSquareBoard():Void {
        var boardPixelSize = boardWidth * tileSize;
        var startX = FlxG.width / 2 - boardPixelSize / 2;
        var startY = FlxG.height / 2 - boardPixelSize / 2;

        for (i in 0...board.length) {
            var tile = new FlxSprite();
            var x:Float = 0;
            var y:Float = 0;

            // Top row.
            if (i < boardWidth) {
                x = startX + i * tileSize;
                y = startY;

            // Right column.
            } else if (i < boardWidth + (boardWidth - 1)) {
                var idx = i - boardWidth + 1;
                x = startX + (boardWidth - 1) * tileSize;
                y = startY + idx * tileSize;

            // Bottom row.
            } else if (i < boardWidth * 2 + (boardWidth - 2)) {
                var idx = i - (boardWidth + boardWidth - 1);
                x = startX + (boardWidth - 2 - idx) * tileSize;
                y = startY + (boardWidth - 1) * tileSize;

            // Left column.
            } else {
                var idx = i - (boardWidth * 2 + boardWidth - 2);
                x = startX;
                y = startY + (boardWidth - 2 - idx) * tileSize;
            }

            // Load graphic.
            switch (board[i]) {
                case Red: tile.loadGraphic("assets/images/redtile.png");
                case Blue: tile.loadGraphic("assets/images/bluetile.png");
                case Green: tile.loadGraphic("assets/images/greentile.png");
                case Black: tile.loadGraphic("assets/images/blackhole.png");
                case Neutral: tile.loadGraphic("assets/images/graytile.png");
            }

            tile.setGraphicSize(tileSize, tileSize);
            tile.updateHitbox();
            tile.x = x;
            tile.y = y;
            tiles.add(tile);
            tilePositions.push({x: x, y: y});
        }
    }

    // Returns the center position of a tile.
    inline function centerPos(i:Int):{x:Float, y:Float} {
        var p = tilePositions[i];
        return {x: p.x + tileSize / 2, y: p.y + tileSize / 2};
    }

    // Moves the player exactly N tiles.
    function movePlayerSteps(steps:Int):Void {
        moving = true;
        var current = (currentPlayer == 1) ? player1 : player2;
        var stepsLeft = steps;

        function stepOnce() {
            if (stepsLeft <= 0) {
                moving = false;
                applyTileEffect(board[current.gridIndex], current);
                updateHUD();
                current.playIdle();

                if (current.gems >= 10) {
                    FlxG.switchState(new GameOverState("Player " + currentPlayer + " wins!"));
                    return;
                }

                currentPlayer = (currentPlayer == 1 ? 2 : 1);
                turnText.text = "Player " + currentPlayer + "'s turn!";
                return;
            }

            current.gridIndex = (current.gridIndex + 1) % board.length;

            var c = centerPos(current.gridIndex);
            var dx = c.x - (current.x + current.width / 2);
            var dy = c.y - (current.y + current.height / 2);
            var dir = (Math.abs(dx) > Math.abs(dy))
                ? (dx > 0 ? "right" : "left")
                : (dy > 0 ? "down" : "up");

            current.startWalk(dir);

            FlxTween.tween(current,
                {x: c.x - current.width / 2, y: c.y - current.height / 2},
                0.25,
                {
                    ease: FlxEase.linear,
                    onComplete: function(_) {
                        stepsLeft--;
                        new FlxTimer().start(0.1, function(_) stepOnce());
                    }
                }
            );
        }

        stepOnce();
    }

    // Applies tile effects.
    function applyTileEffect(tile:TileType, player:Player):Void {
        var popup = new FlxText(player.x, player.y - 40, 150, "");
        popup.setFormat(null, 18, FlxColor.WHITE, "center");
        add(popup);

        switch (tile) {
            case Red:
                FlxG.sound.play("sounds/Dropgem.ogg");
                popup.text = "-1 Gem!";
                popup.color = FlxColor.RED;
                FlxG.camera.shake(0.01, 0.3);
                player.gems = Std.int(Math.max(0, player.gems - 1));

            case Blue:
                FlxG.sound.play("sounds/Getsgem.ogg");
                popup.text = "+2 Gems!";
                popup.color = FlxColor.BLUE;
                player.gems += (player.gridIndex % 2 == 0) ? 2 : 1;

            case Green:
                FlxG.sound.play("sounds/Getsgem.ogg");
                popup.text = "+1 Gem & Checkpoint!";
                popup.color = FlxColor.LIME;
                player.gems += 1;
                player.checkpoint = player.gridIndex;

            case Black:
                FlxG.sound.play("sounds/Blackhole.ogg");
                popup.text = "Back to Checkpoint!";
                popup.color = FlxColor.BLACK;
                FlxG.camera.flash(FlxColor.RED, 0.4);
                player.gridIndex = player.checkpoint;
                player.gems = Std.int(Math.max(0, player.gems - 2));

            case Neutral:
                popup.text = "Safe Tile!";
                popup.color = FlxColor.GRAY;
        }

        FlxTween.tween(popup, {y: popup.y - 30, alpha: 0}, 1.0, {
            ease: FlxEase.quadOut,
            onComplete: function(_) { remove(popup); }
        });
    }

    // Updates the HUD text.
    function updateHUD():Void {
        p1Text.text = "Player 1 : Gems " + player1.gems;
        p2Text.text = "Player 2 : Gems " + player2.gems;
    }
}

// Player class.
class Player extends FlxSprite {
    public var gridIndex:Int = 0;
    public var gems:Int = 0;
    public var checkpoint:Int = 0;

    var pathUp:String;
    var pathDown:String;
    var pathLeft:String;
    var pathRight:String;
    var currentSheet:String = null;
    var lastDir:String = "down";
    var renderSize:Int;

    public function new(x:Float, y:Float, tileSize:Int) {
        super(x, y);

        // File paths for all movement directions.
        pathUp    = "assets/images/walkup.png";
        pathDown  = "assets/images/walkdown.png";
        pathLeft  = "assets/images/walkleft.png";
        pathRight = "assets/images/walkright.png";

        renderSize = Std.int(tileSize * 0.85);

        // Load the default animation.
        loadDirectionSheet(pathDown);
        animation.play("idle");
        antialiasing = true;
    }

    // Loads a new sprite sheet for the given direction if not already active.
    inline function loadDirectionSheet(path:String):Void {
        if (currentSheet == path) return;

        var tmp = new FlxSprite().loadGraphic(path);
        var frameWidth = Std.int(tmp.width / 3);
        var frameHeight = Std.int(tmp.height);
        loadGraphic(path, true, frameWidth, frameHeight);

        animation.add("idle", [1], 0, false);
        animation.add("walk", [0, 1, 2], 8, true);

        setGraphicSize(renderSize, renderSize);
        updateHitbox();
        antialiasing = true;

        currentSheet = path;
    }

    // Returns the correct sprite sheet path for a given direction.
    inline function getSheetForDirection(dir:String):String {
        return switch (dir) {
            case "up": pathUp;
            case "down": pathDown;
            case "left": pathLeft;
            case "right": pathRight;
            default: pathDown;
        }
    }

    // Starts the walking animation in a given direction.
    public function startWalk(dir:String):Void {
        lastDir = dir;
        loadDirectionSheet(getSheetForDirection(dir));
        animation.play("walk");
    }

    // Plays the idle animation facing the last known direction.
    public function playIdle(?dir:String):Void {
        if (dir != null) lastDir = dir;
        loadDirectionSheet(getSheetForDirection(lastDir));
        animation.play("idle");
    }
}