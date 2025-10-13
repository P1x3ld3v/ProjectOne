import flixel.FlxState;
import flixel.FlxG;
import flixel.text.FlxText;
import flixel.util.FlxColor;


class GameOverState extends FlxState {
    var gameOverText:FlxText;
    var restartText:FlxText;
    var winMessage:String;

    public function new(?msg:String = "GAME OVER") {
        super();
        winMessage = msg;
    }

    override public function create():Void {
        super.create();

        FlxG.cameras.bgColor = FlxColor.BLACK;

        gameOverText = new FlxText(0, FlxG.height / 2 - 40, FlxG.width, winMessage);
        gameOverText.setFormat(null, 24, FlxColor.RED, "center");
        add(gameOverText);

        restartText = new FlxText(0, FlxG.height / 2 + 10, FlxG.width, "Press R to Restart");
        restartText.setFormat(null, 16, FlxColor.WHITE, "center");
        add(restartText);
    }

    override public function update(elapsed:Float):Void {
        super.update(elapsed);

        if (FlxG.keys.justPressed.R) {
            FlxG.switchState(new StartState());
        }
    }
}
