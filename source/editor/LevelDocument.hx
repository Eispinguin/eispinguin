//  Eispinguin
//  Copyright (C) 2026 AnatolyStev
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

import lime.graphics.opengl.GLVertexArrayObject;
import states.PlayState;
import haxe.Json;

class LevelPiecePlacement
{
    public var id:String;
    public var x:Int;
    public var y:Int;

    public function new(id:String, x:Int, y:Int)
    {
        this.id = id;
        this.x = x;
        this.y = y;
    }
}

class ObjectPlacement
{
    public var id:String;
    public var x:Int;
    public var y:Int;

    public function new(id:String, x:Int, y:Int)
    {
        this.id = id;
        this.x = x;
        this.y = y;
    }
}

class LevelDocument
{
    public var width:Int;
    public var height:Int;

    public var levelName:String = "";
    public var levelAuthor = "";
    public var levelWeather:String = "";

    public var playerX:Float = 64;
    public var playerY:Float = 64;

    public var music:String = "";

    public var backgroundImage:String = "";

    public var gradientTop:String = "0x8080FF";
    public var gradientBottom:String = "0xFFFFFF";

    public var pieces:Array<LevelPiecePlacement> = [];
    public var objects:Array<ObjectPlacement> = [];

    

    public function new(width:Int, height:Int)
    {
        this.width = width;
        this.height = height;
    }

    public static function fromJson(content:String):LevelDocument
    {
        var root = Json.parse(content);
        var document = new LevelDocument(Std.int(root.width), Std.int(root.height));
        var name = Reflect.field(root, "levelName");
        var author = Reflect.field(root, "levelAuthor");
        var weather = Reflect.field(root, "levelWeather");
        var player = Reflect.field(root, "player");


        document.levelAuthor = author;

        if (document.levelAuthor != null)
        {
            Global.levelAuthor = document.levelAuthor; 
        }
        else 
        {
            document.levelAuthor = "Unknown";
            Global.levelAuthor = document.levelAuthor;
        }

        if (weather != null)
        {
            document.levelWeather = weather;
            Global.levelWeather = document.levelWeather;
        }
        else
        {
            document.levelWeather = "None";
            Global.levelWeather = document.levelWeather;
        }

        if (name != null)
        {
            document.levelName = name;
        }

        if (player != null)
        {
            document.playerX = player.x;
            document.playerY = player.y;
        }

        var music:Dynamic = Reflect.field(root, "music");

        if (music != null) 
        {
            document.music = Std.string(music);
        }

        var backgroundImage:Dynamic = Reflect.field(root, "background");

        if (backgroundImage != null)
        {
            document.backgroundImage = Std.string(backgroundImage);
        }

        var gradientTop:Dynamic = Reflect.field(root, "gradientTop");
        var gradientBottom:Dynamic = Reflect.field(root, "gradientBottom");

        if (gradientTop != null)
        {
            document.gradientTop = Std.string(gradientTop);
        }

        if (gradientBottom != null)
        {
            document.gradientBottom = Std.string(gradientBottom);
        }

        var entries:Array<Dynamic> = cast Reflect.field(root, "pieces");

        if (entries != null)
        {
            for (entry in entries)
            {
                document.pieces.push(new LevelPiecePlacement(Std.string(entry.id), Std.int(entry.x), Std.int(entry.y)));
            }
        }

        var objectEntries:Array<Dynamic> = cast Reflect.field(root, "objects");

        if (objectEntries != null)
        {
            for (entry in objectEntries)
            {
                document.objects.push(new ObjectPlacement(Std.string(entry.id), Std.int(entry.x), Std.int(entry.y)));
            }
        }

        return document;
    }

    public function setName(name:String) {
        levelName = name;
    }

    public function toJson():String
    {
        var pieceData:Array<Dynamic> = [];
        var objectData:Array<Dynamic> = [];

        for (piece in pieces)
        {
            pieceData.push({id: piece.id, x: piece.x, y: piece.y});
        }

        for (object in objects)
        {
            objectData.push({id: object.id, x: object.x, y: object.y});
        }

        return Json.stringify({width: width, height: height, levelName: levelName, levelAuthor: levelAuthor, levelWeather: levelWeather, player: {x: playerX, y: playerY}, music: music, background: backgroundImage, pieces: pieceData, objects: objectData, gradientTop: gradientTop, gradientBottom: gradientBottom}, null, "  ");
    }

    public function getName() {
        return levelName;
    }

    public function getAuthor() {
        return levelAuthor;
    }

    public function setAuthor(author: String) {
        levelAuthor = author;
    }

    public function getWeather() {
        return levelWeather;
    }

    public function setWeather(weather: String) {
        levelWeather =  weather;
    }

    public function getBackground() {
        return backgroundImage;
    }

    public function setBackground(background: String) {
        backgroundImage = background;
    }

}