package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;

class CreditsState extends FlxState
{
    var creditsText:FlxText;

    var speed = 20;
    var increaseOrDecreaseSpeed = 10;

    override public function create()
    {
        super.create();

        var bg = new FlxSprite();
        bg.loadGraphic("assets/images/background/eispi_walk.png", false);
        add(bg);
        
        #if sys
        creditsText = new FlxText(-12, 240, 256,
        "Vaesea - Coding, Level, Art

        AnatolyStev - Coding

        Berkay Aziz Sen - Coding

        Press Space to play.
        Press ESC to return.", 8);
        #else
        creditsText = new FlxText(-12, 240, 256,
        "Vaesea - Coding, Level, Art

        AnatolyStev - Coding

        Berkay Aziz Sen - Coding

        Press ESC to return.", 8);
        #end
        creditsText.setFormat(null, 8, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
        creditsText.borderSize = 1.25;
        creditsText.moves = true;
        creditsText.velocity.y = -speed;
        add(creditsText);
    }

    override public function update(elapsed:Float)
    {
        super.update(elapsed);

        #if sys
        if (FlxG.keys.justPressed.SPACE)
        {
            FlxG.switchState(() -> new PlayState()); // Switch State
        }
        #end

        if (FlxG.keys.justPressed.ESCAPE)
		{
			FlxG.switchState(() -> new MainMenuState());
		}
        
        if (FlxG.keys.justPressed.DOWN)
        {
            creditsText.velocity.y -= increaseOrDecreaseSpeed;
        }
        else if (FlxG.keys.justPressed.UP)
        {
            creditsText.velocity.y += increaseOrDecreaseSpeed;
        }

        if (creditsText.y + creditsText.height < 0) 
        {
            FlxG.switchState(() -> new MainMenuState());
        }
    }
}