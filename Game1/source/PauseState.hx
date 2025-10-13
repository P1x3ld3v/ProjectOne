import flixel.FlxSubState;
import flixel.ui.FlxButton;
import flixel.FlxG;
import flixel.*;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.group.FlxGroup.FlxTypedGroup;

class PauseState extends FlxSubState
{
	var grpBtns:FlxTypedGroup<FlxButton>;
	override public function create(): Void
	{
		var centerX= FlxG.width/2;
        var centerY= FlxG.height/2;
		super.create();

		
		var overlay = new flixel.FlxSprite();
		overlay.makeGraphic(FlxG.width,FlxG.height, 0x88000000);
		add(overlay);

		
		var pauseText = new FlxText(0, FlxG.height / 3, FlxG.width, "Game Paused");
        pauseText.setFormat(null, 24, 0xFFFFFFFF, "center");
        add(pauseText);

       
        // Resume button
        var resumeButton = new FlxButton(0,0,"", onResume);
		resumeButton.loadGraphic("assets/images/ContinueBtn.png",false);
		resumeButton.scale.set(4,4);
        resumeButton.updateHitbox();
        resumeButton.x = centerX-resumeButton.width/2;
        resumeButton.y= centerY-resumeButton.height/2;
		add(resumeButton);

        

        // Restart button
        var restartButton = new FlxButton(0,0,"",onRestart);
        restartButton.loadGraphic("assets/images/restartbtn.png",false);
        restartButton.scale.set(2,2);
        restartButton.x=10;
        restartButton.y=centerY-restartButton.height/2;
        add(restartButton);

        // Quit button
      	var quitButton = new FlxButton(0,0, "",onQuit);
        quitButton.loadGraphic("assets/images/colseBtn.png",false);
        quitButton.scale.set(2,2);
        quitButton.x=FlxG.width-quitButton.width-10;
        quitButton.y=centerY-quitButton.height/2;
        add(quitButton);

        
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (FlxG.keys.justPressed.ESCAPE)
        close();
        
	}

	private function onResume():Void
	{
		close();
	}


    private function onRestart():Void
    {
       
        FlxG.switchState(new PlayState());
    }

    private function onQuit():Void
    {
     
        FlxG.switchState(new StartState());
    }
}