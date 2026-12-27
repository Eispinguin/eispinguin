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

import openfl.Assets;
import openfl.display.Bitmap;
import flixel.system.FlxAssets.FlxGraphicAsset;
import haxe.Json;
import openfl.Assets;
import openfl.display.BitmapData;
import flixel.graphics.FlxGraphic;

class WeatherType
{
    public var id:String;
    public var name:String;
    public var particleTexture:FlxGraphicAsset;
	public var particleFrequency:Float;
	public var minParticleVelocityX:Float;
	public var minParticleVelocityY:Float;
	public var maxParticleVelocityX:Float;
	public var maxParticleVelocityY:Float;
	public var particleQuantity:Int;
    public var bitmap:BitmapData;

    public function new(
    id:String,
    name:String,
    particleTexture:FlxGraphicAsset,
	particleFrequency:Float,
	minParticleVelocityX:Float,
	minParticleVelocityY:Float,
	maxParticleVelocityX:Float,
	maxParticleVelocityY:Float,
	particleQuantity:Int,
    bitmap:BitmapData)
    {
        this.id = id;
        this.name = name;
        this.particleTexture = particleTexture;
        this.particleFrequency = particleFrequency;
        this.particleQuantity = particleQuantity;
        this.minParticleVelocityX = minParticleVelocityX;
        this.maxParticleVelocityX = maxParticleVelocityX;
        this.minParticleVelocityY = minParticleVelocityY;
        this.maxParticleVelocityY = maxParticleVelocityY;
        this.bitmap = bitmap;
    }
}

class WeatherLibrary
{
    public var weatherTypes:Array<WeatherType> = [];

    public function new()
    {
    }

    public static function load(path:String):WeatherLibrary
    {
        var library = new WeatherLibrary();

        var root:Dynamic = Json.parse(Assets.getText(path));
        var entries:Array<Dynamic> = cast Reflect.field(root, "weather");

        if (entries != null)
        {
            for (entry in entries)
            {
                var id = Std.string(entry.id);
                var name = Std.string(entry.name);
                var particleTexture = Std.string(entry.particleTexture);
                var particleFrequency = Std.parseFloat(Std.string(entry.particleFrequency));
                var particleQuantity = Std.parseInt(Std.string(entry.particleQuantity));
                var maxParticleVelocityX = Std.parseFloat(Std.string(entry.maxParticleVelocityX));
                var minParticleVelocityX = Std.parseFloat(Std.string(entry.minParticleVelocityX));
                var maxParticleVelocityY = Std.parseFloat(Std.string(entry.maxParticleVelocityY));
                var minParticleVelocityY = Std.parseFloat(Std.string(entry.minParticleVelocityY));

                var bitmap:BitmapData = null;
                var texture:FlxGraphicAsset = null;

                if (particleTexture != "")
                {
                    texture = FlxGraphic.fromAssetKey(particleTexture);
                    bitmap = Assets.getBitmapData(particleTexture);
                }
                
                library.weatherTypes.push(new WeatherType(    
                    id,
                    name,
                    texture,
	                particleFrequency,
	                minParticleVelocityX,
	                minParticleVelocityY,
	                maxParticleVelocityX,
	                maxParticleVelocityY,
	                particleQuantity,
                    bitmap));
            }
        }

        return library;
    }

    public function getById(id:String):WeatherType
    {
        for (weatherType in weatherTypes)
        {
            if (weatherType.id == id)
            {
                return weatherType;
            }
        }

        throw "Unknown object ID: " + id;
    }

    public function findIndex(id:String):Int
    {
        for (i in 0...weatherTypes.length)
        {
            if (weatherTypes[i].id.toLowerCase() == id.toLowerCase())
            {
                return i;
            }
        }
        
        return -1;
    }
}