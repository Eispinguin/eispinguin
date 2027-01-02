//  Eispinguin
//  Copyright (C) 2026 Vaesea <sophieballvaesea@proton.me>
//                2026 AnatolyStev
//
//  This program is free software; you can redistribute it and/or
//  modify it under the terms of the GNU General Public License
//  as published by the Free Software Foundation; either version 2
//  of the License, or (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program; if not, write to the Free Software
//  Foundation, Inc., 59 Temple Place - Suite 330, Boston, MA  02111-1307, USA.

package states;

import haxe.Json;
import Settings.Localization;
import editor.LevelEditorState;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.text.FlxText;
import flixel.util.FlxColor;

class MainMenuState extends FlxState
{
    var menuBox:FlxSprite;
    var logo:FlxSprite;

    #if sys
    var settingsJson:Dynamic = Json.parse(sys.io.File.getContent("assets/data/settings.json"));
    #end
    var menuBoxState:String = "Main Menu";

    var menuItems:FlxTypedGroup<FlxText>;
    var options:Array<String> = [];
    var contributors:Array<String> = [];
    var currentSelected:Int = 0;

    var dictionary = Localization.dictionary;

    override public function create()
    {
        super.create();
        
        if (dictionary != null) {
        #if sys
        options = [dictionary["play"], dictionary["editor"], dictionary["credits"], dictionary["settings"], dictionary["quit"]];
        #else
        options = [dictionary["play"]];
        #end
        }
        else {
        #if sys
        options = ["Start Game", "Level Editor", "Credits", "Settings", "Quit", "Failed to load language file!!!"];
        #else
        options = ["Start Game"];
        #end
        }

        FlxG.timeScale = 1.0;

        // Check if song is playing, if it is, stop song. This if statement is here just to avoid a really weird crash
        if (FlxG.sound.music != null)
        {
            FlxG.sound.music.stop();
        }

        Global.currentLevel = 0;

        // Adding Main Menu background
        var bg = new FlxSprite();
        bg.loadGraphic("assets/images/background/eispi_walk.png", false);
        add(bg);

        logo = new FlxSprite(0, 75);
        logo.loadGraphic("assets/images/engine/menu/logo.png");
        logo.screenCenter(X);
        add(logo);

        menuBox = new FlxSprite();
        add(menuBox);

        menuItems = new FlxTypedGroup<FlxText>();
        add(menuItems);

        var paddingX:Int = 32;
        var paddingY:Int = 16;
        var itemSpacing:Int = 12;
        var maxWidth:Float = 0;
        var totalHeight:Float = 0;

        for (i in 0...options.length)
        {
            var item = new FlxText(0, 0, 0, options[i], 16);
            item.ID = i;
            item.font = "assets/fonts/Arimo-Regular.ttf";
            item.setBorderStyle(OUTLINE, 0xFF000000, 1);
            item.antialiasing = true;

            menuItems.add(item);

            if (item.width > maxWidth)
            {
                maxWidth = item.width;
            }

            totalHeight += item.height;

            if (i < options.length - 1)
            {
                totalHeight += itemSpacing;
            }
        }     

        var boxWidth:Int = Math.ceil(maxWidth + (paddingX * 2));
        var boxHeight:Int = Math.ceil(totalHeight + (paddingY * 2));

        menuBox.makeGraphic(boxWidth, boxHeight, FlxColor.fromRGB(200, 225, 255, 150));
        menuBox.screenCenter(X);
        menuBox.y = (FlxG.height * 0.5) + (menuBox.height * 0.5);

        var currentY:Float = menuBox.y + paddingY;

        menuItems.forEach(function(item:FlxText)
        {
            item.x = Math.round((menuBox.x + menuBox.width * 0.5) - item.width * 0.5);
            item.y = Math.round(currentY);
            item.font = "assets/fonts/Arimo-Regular.ttf";
            item.setBorderStyle(OUTLINE, 0xFF000000, 1);

            currentY += Math.ceil(item.height) + itemSpacing;
        });

        updateVisuals();
    }

    override public function update(elapsed:Float)
    {
        super.update(elapsed);

        if (FlxG.keys.justPressed.UP)
        {
            changeSelection(-1);
        }
        if (FlxG.keys.justPressed.DOWN)
        {
            changeSelection(1);
        }
        if (FlxG.keys.anyJustPressed([ENTER, SPACE]))
        {
            selectOption();
        }

        menuItems.forEach(function(item:FlxText) 
        {
            if (FlxG.mouse.overlaps(item))
            {
                if (FlxG.mouse.justMoved && currentSelected != item.ID)
                {
                    currentSelected = item.ID;
                    updateVisuals();
                }

                if (FlxG.mouse.justPressed)
                {
                    selectOption();
                }
            }
        });
    }

    function changeSelection(change:Int)
    {
        currentSelected += change;

        if (currentSelected < 0)
        {
            currentSelected = options.length - 1;
        }
        if (currentSelected >= options.length)
        {
            currentSelected = 0;
        }

        updateVisuals();
    }

    function changeOptions(options:Array<String>)
    {
        this.options = options;
        menuItems.clear();

        var paddingX:Int = 32;
        var paddingY:Int = 16;
        var itemSpacing:Int = 12;
        var maxWidth:Float = 0;
        var totalHeight:Float = 0;

        for (i in 0...options.length)
        {
            var item = new FlxText(0, 0, 0, options[i], 16);
            item.ID = i;
            item.font = "assets/fonts/Arimo-Regular.ttf";
            item.setBorderStyle(OUTLINE, 0xFF000000, 1);
            item.antialiasing = true;

            menuItems.add(item);

            if (item.width > maxWidth)
            {
                maxWidth = item.width;
            }

            totalHeight += item.height;

            if (i < options.length - 1)
            {
                totalHeight += itemSpacing;
            }
        }

        var currentY:Float = menuBox.y + paddingY;

        menuItems.forEach(function(item:FlxText)
        {
            item.x = Math.round((menuBox.x + menuBox.width * 0.5) - item.width * 0.5);
            item.y = Math.round(currentY);
            item.font = "assets/fonts/Arimo-Regular.ttf";
            item.setBorderStyle(OUTLINE, 0xFF000000, 1);

            currentY += Math.ceil(item.height) + itemSpacing;
        });

        updateVisuals();
    }

    function updateVisuals()
    {
        menuItems.forEach(function(item:FlxText)
        {
            if (item.ID == currentSelected)
            {
                item.color = 0xFF5F5FFF;
            }
            else
            {
                item.color = FlxColor.WHITE;
            }
        });
    }

    function openMenu(state: String)
    {
        if (state == "Main Menu")
        {
            if (dictionary != null) {
            #if sys
            changeOptions([dictionary["play"], dictionary["editor"], dictionary["credits"], dictionary["settings"], dictionary["quit"]]);
            #else
            changeOptions([dictionary["play"]]);
            #end
            }
            else {
            #if sys
            changeOptions(["Start Game", "Level Editor", "Credits", "Settings", "Quit", "Failed to load language file!!!"]);
            #else
            changeOptions(["Start Game"]);
            #end
            }
            menuBoxState = "Main Menu";
        }
        else if (state == "Settings")
        {
            if(dictionary != null)
            {
            changeOptions([dictionary["language"], dictionary["back"]]);
            }
            else
            {
            changeOptions(["Language", "Back"]);
            }
            menuBoxState = "Settings";
        }
        else if (state == "Language")
        {
            if (dictionary != null)
            {
            changeOptions(["English", "Turkish", dictionary["back"]]);
            }
            else 
            {
            changeOptions(["English", "Turkish", "Back"]);
            }
            menuBoxState = "Language";
        }
    }

    function setLanguage(languageFile:String)
    {
        #if sys
        settingsJson.languageFile = languageFile;

        var updated = Json.stringify(settingsJson, null, "  ");
        sys.io.File.saveContent("assets/data/settings.json", updated);

        Localization.loadLanguage(Reflect.field(settingsJson, "languageFile"));
        dictionary = Localization.dictionary;
        #else
        trace("Setting language is not available for this platform!");
        #end
    }

    function selectOption()
    {
        if (menuBoxState == "Main Menu")
        {
            #if sys
            openMenu("Main Menu");

            switch(currentSelected)
            {
                case 0:
                    FlxG.switchState(() -> new PlayState());
                case 1:
                    FlxG.switchState(() -> new LevelEditorState("assets/data/levels/blank.json", "levels/level1.json"));
                case 2:
                    FlxG.switchState(() -> new CreditsState());
                case 3:
                    openMenu("Settings");
                    currentSelected = 0;
                case 4:
                    Sys.exit(0);
            }

            #else
            FlxG.switchState(() -> new PlayState());
            #end
        }
        // Settings state
        else if (menuBoxState == "Settings")
        {

        openMenu("Settings");

        switch(currentSelected)
        {
            case 0:
                openMenu("Language");
                currentSelected = 0;
            case 1:
                openMenu("Main Menu");
                currentSelected = 0;
        }

        }

        // Language state
        else if (menuBoxState == "Language")
        {
            openMenu("Language");
            
            switch(currentSelected)
            {
                // English
                case 0:
                setLanguage("assets/data/languages/english.json");
                currentSelected = 0;

                // Turkish
                case 1:
                setLanguage("assets/data/languages/turkish.json");
                currentSelected = 0;

                case 2:
                openMenu("Settings");
                currentSelected = 0;
            }
        }
    }
}