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

package;

import openfl.Assets;
import Settings.KeyBinding;
import haxe.Json;
import Settings.Localization;
import flixel.FlxGame;
import openfl.display.Sprite;
import states.MainMenuState;

class Main extends Sprite
{
	public function new()
	{
		super();
		try {
		var json = Json.parse(Assets.getText("assets/data/settings.json"));
		Localization.loadLanguage(Reflect.field(json, "languageFile"));
		KeyBinding.loadKeys("assets/data/settings.json");
		}
		catch(e: haxe.Exception)
		{
			trace("Failed to load settings file: " + e);
		}
		Global.loadLevels();
		addChild(new FlxGame(0, 0, MainMenuState));
	}
}
