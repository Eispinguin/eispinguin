//  Eispinguin
//  Copyright (C) 2026 Berkay Aziz Şen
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

import haxe.DynamicAccess;
import haxe.Json;

class Localization 
{
    public static var dictionary:Map<String, String>;

    public static function loadLanguage(languageFile:String) 
    {
        try 
        {
            #if sys
            var json = sys.io.File.getContent(languageFile);
            var root:DynamicAccess<Dynamic> = Json.parse(json);
            dictionary = new Map<String, String>();

            for (key => value in root)
            {
                if (Std.isOfType(value, String)) 
                {
                    dictionary[key] = cast(value, String);
                }
            }
            #else
            trace("Language loading is unavailable on this platform!");
            #end
        }
        catch(e: haxe.Exception) 
        {
            trace("Failed to load language file: " + e);
        }
    }
}

class KeyBinding 
{
    public static var keyBindings:Map<String, String>;

        public static function loadKeys(settingsFile:String) 
        {
            try 
            {
                #if sys
                var json = sys.io.File.getContent(settingsFile);
                var root:DynamicAccess<Dynamic> = Json.parse(json);
                keyBindings = new Map<String, String>();

                for (key => value in root)
                {
                    if (Std.isOfType(value, String)) 
                    {
                        keyBindings[key] = cast(value, String);
                    }
                }
                #else
                trace("Loading key bindings is unavailable on this platform!");
                #end
            }
            catch(e: haxe.Exception) 
            {
                trace("Failed to load keybindings: " + e);
            }
    }
}