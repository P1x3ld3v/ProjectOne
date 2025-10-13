package;

import flixel.FlxState;
import flixel.FlxG;
import flixel.text.FlxText;
import flixel.ui.FlxButton;
import flixel.util.FlxColor;
import flixel.FlxSprite;

class MenuState extends FlxState
{
    var title:FlxText;
    var playButton:FlxButton;
    var infoButton:FlxButton;
    var quitButton:FlxButton;
    var bg:FlxSprite;

    override public function create():Void
    {
        super.create();

      
        bg = new FlxSprite();
        bg.makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
        add(bg);

       
        title = new FlxText(0, FlxG.height * 0.25, FlxG.width, "BLOCK PARTY");
        title.setFormat(null, 48, FlxColor.YELLOW, "center", FlxTextBorderStyle.SHADOW, FlxColor.BLACK);
        title.borderSize = 4;
        add(title);

    
        playButton = createStyledButton(FlxG.height * 0.55, "PLAY", onPlay);
        infoButton = createStyledButton(FlxG.height * 0.65, "INSTRUCTIONS", onInfo);
        quitButton = createStyledButton(FlxG.height * 0.75, "QUIT", onQuit);

        add(playButton);
        add(infoButton);
        add(quitButton);

       
        var footer = new FlxText(0, FlxG.height - 30, FlxG.width, "Press ENTER or click PLAY");
        footer.setFormat(null, 12, FlxColor.GRAY, "center");
        add(footer);
    }

    function createStyledButton(y:Float, text:String, callback:Void->Void):FlxButton
    {
        var btn = new FlxButton(0, y, text, callback);
        btn.makeGraphic(200, 50, FlxColor.YELLOW);
        btn.x = (FlxG.width - btn.width) / 2;

        // Label styling — black by default
        btn.label.setFormat(null, 20, FlxColor.BLACK, "center");

        // Create glow effect behind button
        var glow = new FlxSprite(btn.x - 4, btn.y - 4);
        glow.makeGraphic(208, 58, FlxColor.YELLOW);
        glow.alpha = 0;
        add(glow);
        glow.scrollFactor.set();

        // Button setup
        btn.scrollFactor.set();

        // Hover behavior — highlight glow + white text
        btn.onOver.callback = function() {
            glow.alpha = 0.4;
            btn.label.color = FlxColor.WHITE;
        };
        btn.onOut.callback = function() {
            glow.alpha = 0;
            btn.label.color = FlxColor.BLACK;
        };

        return btn;
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (FlxG.keys.justPressed.ENTER)
            onPlay();
    }

    function onPlay():Void
    {
        FlxG.camera.fade(FlxColor.BLACK, 0.3, false, function() {

            FlxG.switchState(new PlayState());
        });
    }

    function onInfo():Void
    {
        FlxG.camera.flash(FlxColor.YELLOW, 0.2);
        FlxG.log.notice("TODO: Add Instructions screen");
    }

    function onQuit():Void
    {
        FlxG.camera.fade(FlxColor.BLACK, 0.3, false, function() {
            Sys.exit(0);
        });
    }
}
