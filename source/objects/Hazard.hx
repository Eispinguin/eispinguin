package objects;

import editor.LevelEditorState;
import flixel.FlxG;
import flixel.FlxSprite;
import states.PlayState;

class Hazard extends FlxSprite
{
    public function new(x:Float, y:Float)
    {
        super(x, y);

        loadGraphic("assets/images/groundpieces/metal/smallblock.png");

        setSize(65, 65);
        offset.set(0, 0);
    }

    public function touch() {

        if (!solid)
        {
            return;
        }

        solid = false;

        if (Global.PS.editorPlaytest)
        {
            FlxG.switchState(() -> new LevelEditorState(Global.PS.editorLevelPath, Global.PS.editorSavePath, Global.PS.editorPlaytestJson, Global.PS.editorHistory, Global.PS.editorCurrentFilePath));
            return;
        }
    }

}

