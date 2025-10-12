package;

import flixel.FlxState;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;

enum TileType {
    Red;
    Blue;
    Green;
    Black;
    Neutral;
}

class Player {
    public var sprite:FlxSprite;
    public var position:Int = 0;
    public var gems:Int = 0;
    public var checkpoint:Int = 0;

    public function new(x:Float, y:Float) {
        sprite = new FlxSprite(x, y);
        sprite.makeGraphic(16, 16, FlxColor.YELLOW);
    }
}

class PlayState extends FlxState {
    var board:Array<TileType>;
    var tiles:FlxGroup;
    var player:Player;
    var tileSize:Int = 32;
    var rollText:FlxText;
    var gemText:FlxText;

    override public function create():Void {
        super.create();

        board = [
            TileType.Neutral, TileType.Blue, TileType.Red, TileType.Green,
            TileType.Blue, TileType.Black, TileType.Red, TileType.Blue,
            TileType.Green, TileType.Red
        ];

        tiles = new FlxGroup();
        for (i:Int in 0...board.length) {
            var tile = new FlxSprite(i * tileSize, 100);
            tile.makeGraphic(tileSize, tileSize, tileColor(board[i]));
            tiles.add(tile);
        }
        add(tiles);

        player = new Player(0, 100);
        add(player.sprite);

        rollText = new FlxText(10, 10, 200, "Press SPACE to roll!");
        gemText = new FlxText(10, 30, 200, "Gems: 0");
        add(rollText);
        add(gemText);
    }

    override public function update(elapsed:Float):Void {
        super.update(elapsed);
    }

    function applyTileEffect(tile:TileType, player:Player):Void {
        if (tile == TileType.Red) {
            // Red tile: lose gem and fall back one space
            player.position = Math.max(0, player.position - 1);
            player.gems = Math.max(0, player.gems - 1);
        }
        else if (tile == TileType.Blue) {
            // Blue tile: gain gem (extra if even-numbered tile)
            player.gems += 1;
            if (player.position % 2 == 0) player.gems += 1;
        }
        else if (tile == TileType.Green) {
            // Green tile: move forward one extra space
            player.position = Math.min(board.length - 1, player.position + 1);
        }
        else if (tile == TileType.Black) {
            // Black tile: restart to checkpoint, lose 2 gems
            player.position = player.checkpoint;
            player.gems = Math.max(0, player.gems - 2);
        }

        player.sprite.x = player.position * tileSize;
        player.sprite.y = 100;
        gemText.text = "Gems: " + player.gems;
    }

    function tileColor(tile:TileType):Int {
        if (tile == TileType.Red) return FlxColor.RED;
        else if (tile == TileType.Blue) return FlxColor.BLUE;
        else if (tile == TileType.Green) return FlxColor.GREEN;
        else if (tile == TileType.Black) return FlxColor.BLACK;
        else return FlxColor.GRAY;
    }
}

