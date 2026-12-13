//  Eispinguin
//  Copyright (C) 2026 AnatolyStev
//                2026 Berkay Aziz Şen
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

package editor;

import haxe.Json;
import openfl.Assets;

class Background
{
    public var name:String;
    public var asset:String;

    public function new(name:String, asset:String)
    {
        this.name = name;
        this.asset = asset;
    }
}

class BackgroundLibrary
{
    public var backgroundImages:Array<Background> = [];

    public function new()
    {
        backgroundImages.push(new Background("No Background", ""));
    }

    public static function load(path:String):BackgroundLibrary
    {
        var library = new BackgroundLibrary();
        var root:Dynamic = Json.parse(Assets.getText(path));
        var entries:Array<Dynamic> = cast Reflect.field(root, "backgrounds");

        if (entries != null)
        {
            for (entry in entries)
            {
                var name = Std.string(entry.name);
                var asset = Std.string(entry.asset);

                if (asset == "")
                {
                    continue;
                }

                library.backgroundImages.push(new Background(name, asset));
            }
        }

        return library;
    }

    public function findOrAdd(asset:String):Int
    {
        for (i in 0...backgroundImages.length)
        {
            if (backgroundImages[i].asset == asset)
            {
                return i;
            }
        }

        backgroundImages.push(new Background("Custom Background", asset));

        return backgroundImages.length - 1;
    }
}