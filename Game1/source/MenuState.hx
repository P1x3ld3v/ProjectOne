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
    var helpPanel:FlxSprite;
    var helpText:FlxText;
    var closeBtn:FlxButton;
    var helpBg:FlxSprite;
    var runner:FlxSprite;

    override public function create():Void
    {
        super.create();

        FlxG.sound.playMusic("sounds/PixelParty_TannerBell_studio.wav", 1.0, true);
        FlxG.sound.music.persist = true;

        bg = new FlxSprite();
        bg.makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
        add(bg);
       
        title = new FlxText(0, FlxG.height * 0.25, FlxG.width, "BLOCK PARTY");
        title.setFormat(null, 48, FlxColor.YELLOW, "center", FlxTextBorderStyle.SHADOW, FlxColor.BLACK);
        title.borderSize = 4;
        add(title);

        helpBg = new FlxSprite();
        helpBg.makeGraphic(FlxG.width, FlxG.height, FlxColor.fromRGB(0,0,0,200));
        helpBg.visible = false;
        add(helpBg);
    
        playButton = createStyledButton(FlxG.height * 0.55, "PLAY", onPlay);
        infoButton = createStyledButton(FlxG.height * 0.65, "INSTRUCTIONS", onInfo);
        quitButton = createStyledButton(FlxG.height * 0.75, "QUIT", onQuit);

        add(playButton);
        add(infoButton);
        add(quitButton);

       
        var footer = new FlxText(0, FlxG.height - 30, FlxG.width, "Press ENTER or click PLAY");
        footer.setFormat(null, 12, FlxColor.GRAY, "center");
        add(footer);

        // Background overlay
        helpBg = new FlxSprite();
        helpBg.makeGraphic(FlxG.width, FlxG.height, FlxColor.fromRGB(0, 0, 0, 180));
        helpBg.visible = false;
        add(helpBg);

        // Blue help panel
        helpPanel = new FlxSprite(FlxG.width / 2 - 180, FlxG.height / 2 - 150);
        helpPanel.makeGraphic(360, 300, FlxColor.fromRGB(25, 40, 70, 230));
        helpPanel.visible = false;
        add(helpPanel);

        // Help text
        helpText = new FlxText(helpPanel.x + 20, helpPanel.y + 20, 320,
            "HOW TO PLAY:\n\n" +
            "• Press SPACE to roll the dice.\n" +
            "• Move forward the number rolled.\n" +
            "• Each tile affects your gems:\n" +
            "   - Red: Lose 1 gem & move back\n" +
            "   - Blue: Gain gems\n" +
            "   - Green: Move ahead +1 space\n" +
            "   - Black: Return to checkpoint\n\n" +
            "Goal: End the game with the most gems!"
        );
        helpText.setFormat(null, 14, FlxColor.WHITE, "left");
        helpText.visible = false;
        add(helpText);

        // Close button
        closeBtn = new FlxButton(0, 0, "Close", hideHelp);
        closeBtn.x = helpPanel.x + (helpPanel.width - closeBtn.width) / 2;
        closeBtn.y = helpPanel.y + helpPanel.height - 30;
        closeBtn.visible = false;
        add(closeBtn);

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
                    FlxG.sound.play("sounds/Popnoise.ogg");

        FlxG.camera.fade(FlxColor.BLACK, 0.3, false, function() {


            FlxG.switchState(new PlayState());
        });
    }

    function onInfo():Void
    {
        FlxG.camera.flash(FlxColor.YELLOW, 0.2);
        FlxG.sound.play("sounds/Popnoise.ogg");

        helpBg.visible = true;
        helpPanel.visible = true;
        helpText.visible = true;
        closeBtn.visible = true;

        // Disable interaction with menu buttons
        playButton.active = false;
        infoButton.active = false;
        quitButton.active = false;
    }

    function hideHelp():Void {
    helpBg.visible = helpPanel.visible = helpText.visible = closeBtn.visible = false;

    // Re-enable menu buttons
    playButton.active = true;
    infoButton.active = true;
    quitButton.active = true;

}


    function onQuit():Void
    {
        FlxG.camera.fade(FlxColor.BLACK, 0.3, false, function() {
        FlxG.sound.play("sounds/Popnoise.ogg");

            Sys.exit(0);
        });
    }
}
