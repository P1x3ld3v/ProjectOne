package;

import flixel.FlxState;
import flixel.FlxG;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.FlxSprite;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.util.FlxTimer;

class StartState extends FlxState {
    var titleText:FlxText;
    var infoText:FlxText;
    var bombFlash:FlxSprite;
    var started:Bool = false;
    var bg:FlxSprite;

    override public function create():Void {
        super.create();

        
         bg = new FlxSprite();
        bg.loadGraphic("assets/images/back.png");
        add(bg);

        
        titleText = new FlxText(0, FlxG.height / 2 - 60, FlxG.width, "ARE YOU READY TO PARTY?");
        titleText.setFormat(null, 36, FlxColor.YELLOW, "center");
        add(titleText);

       
        infoText = new FlxText(0, FlxG.height / 2 + 20, FlxG.width, "Press SPACE to Start");
        infoText.setFormat(null, 16, FlxColor.GRAY, "center");
        add(infoText);

      
        bombFlash = new FlxSprite();
        bombFlash.makeGraphic(FlxG.width, FlxG.height, FlxColor.YELLOW);
        bombFlash.alpha = 0;
        add(bombFlash);

       
        FlxTween.tween(infoText, {alpha: 0.3}, 1.2, {type: FlxTweenType.PINGPONG, ease: FlxEase.sineInOut});
    }

    override public function update(elapsed:Float):Void {
        super.update(elapsed);

        if (!started && FlxG.keys.justPressed.SPACE) {
            started = true;
            startExplosion();
        }
    }

    function startExplosion():Void {
        FlxG.sound.play("sounds/gamestart.ogg"); // Play sound here

        FlxG.camera.flash(FlxColor.YELLOW, 0.2);
        FlxG.camera.shake(0.02, 0.3);

        bombFlash.alpha = 1;
        FlxTween.tween(bombFlash, {alpha: 0}, 0.6, {ease: FlxEase.quadOut});

        FlxTween.tween(titleText.scale, {x: 0, y: 0}, 0.6, {ease: FlxEase.backIn});
        FlxTween.tween(titleText, {alpha: 0}, 0.5);
        FlxTween.tween(infoText, {alpha: 0}, 0.3);

        var timer = new FlxTimer();
        timer.start(1.2, function(_) {
            FlxG.switchState(new MenuState());
        });
    }
}
