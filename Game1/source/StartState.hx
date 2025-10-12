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

    override public function create():Void {
        super.create();

        
        FlxG.cameras.bgColor = FlxColor.BLACK;

        
        titleText = new FlxText(0, FlxG.height / 2 - 60, FlxG.width, "ARE YOU READY TO PARTY?");
        titleText.setFormat(null, 36, FlxColor.YELLOW, "center");
        add(titleText);

        // === Subtext ===
        infoText = new FlxText(0, FlxG.height / 2 + 20, FlxG.width, "Press SPACE to Start");
        infoText.setFormat(null, 16, FlxColor.GRAY, "center");
        add(infoText);

        // === Flash overlay for explosion ===
        bombFlash = new FlxSprite();
        bombFlash.makeGraphic(FlxG.width, FlxG.height, FlxColor.YELLOW);
        bombFlash.alpha = 0;
        add(bombFlash);

        // === Subtle pulsing for infoText ===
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
        // Quick yellow flash + camera shake
        FlxG.camera.flash(FlxColor.YELLOW, 0.2);
        FlxG.camera.shake(0.02, 0.3);

        // Simulate expanding yellow explosion overlay
        bombFlash.alpha = 1;
        FlxTween.tween(bombFlash, {alpha: 0}, 0.6, {ease: FlxEase.quadOut});

        // Shrink and fade title for nice transition
        FlxTween.tween(titleText.scale, {x: 0, y: 0}, 0.6, {ease: FlxEase.backIn});
        FlxTween.tween(titleText, {alpha: 0}, 0.5);
        FlxTween.tween(infoText, {alpha: 0}, 0.3);

        // Use a timer instead of delayedCall
        var timer = new FlxTimer();
        timer.start(0.7, function(_) {
            FlxG.switchState(new MenuState());
        });
    }
}
