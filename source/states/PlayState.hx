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

package states;

import objects.PowerUp;
import flixel.system.FlxAssets.FlxGraphicAsset;
import lime.math.Vector2;
import flixel.graphics.FlxGraphic;
import flixel.effects.particles.FlxParticle;
import states.substates.LevelIntro;
import characters.Player;
import collision.GroundPiece;
import collision.TerrainManager;
import collision.TerrainPhysics;
import editor.EditorHistory;
import editor.LevelDocument;
import editor.LevelEditorState;
import editor.LevelObjectLibrary;
import flixel.FlxG;
import flixel.FlxObject;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.util.FlxColor;
import flixel.util.FlxGradient;
import objects.Goal;
import objects.Hazard;
import openfl.Assets;
import util.GroundPieceDefinition;
import flixel.effects.particles.FlxEmitter.FlxTypedEmitter;
import flixel.graphics.FlxGraphic.fromAssetKey;
import flixel.addons.display.FlxBackdrop;

class PlayState extends FlxState
{
	public var terrain:TerrainManager;
	var terrainPhysics:TerrainPhysics;

	var player:Player;

	public var entities:FlxTypedGroup<FlxObject>;

	public var editorPlaytestJson:Null<String>;
	public var editorLevelPath:Null<String>;
	public var editorSavePath:Null<String>;
	public var editorHistory:Null<editor.EditorHistory>;
	public var editorPlaytest:Bool = false;
	public var editorCurrentFilePath:Null<String>;
	public var particleEmitter:FlxTypedEmitter<FlxParticle>;
	public var particleTexture:FlxGraphic;
	public var particleFrequency:Float;
	public var minParticleVelocityX:Float;
	public var minParticleVelocityY:Float;
	public var maxParticleVelocityX:Float;
	public var maxParticleVelocityY:Float;
	public var particleQuantity:Int;
	public var backgroundImage:FlxGraphicAsset;

	var levelPath:String;

	var levelGradient:FlxSprite;


	public function new(?levelPath:String, ?playtestJson:String, ?editorLevelPath:String, ?editorSavePath:String, ?editorHistory:EditorHistory, ?editorCurrentFilePath:String)
	{
		super();

		Global.PS = this;

		this.editorPlaytestJson = playtestJson;
		this.editorLevelPath = editorLevelPath;
		this.editorSavePath = editorSavePath;
		this.editorHistory = editorHistory;

		this.editorCurrentFilePath = editorCurrentFilePath;

		this.editorPlaytest = playtestJson != null;

		this.levelPath = levelPath == null ? Global.levels[Global.currentLevel] : levelPath;

	}

	override public function create()
	{
		super.create();

		FlxG.mouse.visible = false;

        var groundpieceLibrary = GroundPieceLibrary.load("assets/data/groundpieces.json");
		var objectLibrary = LevelObjectLibrary.load("assets/data/objects.json");
		var json = editorPlaytestJson != null ? editorPlaytestJson : Assets.getText(levelPath);
		var document = LevelDocument.fromJson(json);

		terrain = new TerrainManager(document.width, document.height);

		var pieces:Array<GroundPiece> = [];

		for (placement in document.pieces)
		{
			var definition = groundpieceLibrary.getById(placement.id);

			pieces.push(new GroundPiece(definition.bitmap, placement.x, placement.y, definition.type, definition.collisionMask));
		}

		addLevelGradient(document);

        if (document.backgroundImage != null && document.backgroundImage != "")
		{
			backgroundImage = fromAssetKey(document.backgroundImage, false, true);	
			var backdrop = new FlxBackdrop(backgroundImage, XY, 0, 0);
		    backdrop.scrollFactor.set(0.5, 0.5);
		    add(backdrop);
		}



		terrain.addPieces(pieces);
		add(terrain.sprite);

		terrainPhysics = new TerrainPhysics(terrain);

		entities = new FlxTypedGroup<FlxObject>();

		if (Global.levelWeather == "Rain" || Global.levelWeather == "Snow")
		{
		 if (Global.levelWeather == "Rain")
		 {
			particleTexture = fromAssetKey("assets/images/particles/rain.png",false, true);
			particleFrequency = 0.01;
			maxParticleVelocityX = 100;
			minParticleVelocityX = 50;		
			minParticleVelocityY = 150;
			maxParticleVelocityY = 300;
			particleQuantity = 300;
		 }
		 else if (Global.levelWeather == "Snow")
		 {
			particleTexture = fromAssetKey("assets/images/particles/snow.png",false, true);
			particleFrequency = 0.08;
			maxParticleVelocityX = -10;
			minParticleVelocityX = 20;		
			minParticleVelocityY = 50;
			maxParticleVelocityY = 150;
			particleQuantity = 100;
		 } 
         if (particleTexture != null)
		 {
		 particleEmitter = new FlxTypedEmitter(0, -10, 400);
         particleEmitter.width = FlxG.width * 2.0;
         particleEmitter.launchMode = SQUARE;
         particleEmitter.velocity.set(minParticleVelocityX, minParticleVelocityY, maxParticleVelocityX, maxParticleVelocityY);
         particleEmitter.lifespan.set(30.0, 40.0);
         add(particleEmitter);

         particleEmitter.loadParticles(particleTexture, particleQuantity, 16, false, false);
         particleEmitter.start(false, particleFrequency);
		 }
	    }



		for (placement in document.objects)
		{
			var definition = objectLibrary.getById(placement.id);

			switch (definition.id)
			{
				case "goal":
					entities.add(new Goal(placement.x + 33, placement.y + 33));

				case "big_hazard":
				    entities.add(new Hazard(placement.x, placement.y, 64, 64, "assets/images/objects/hazard/bighazard.png"));

				case "small_hazard":
				    entities.add(new Hazard(placement.x, placement.y, 32, 32, "assets/images/objects/hazard/smallhazard.png"));

				case "crystal":
					entities.add(new PowerUp(placement.x, placement.y, "Crystal"));

				default:
					trace("Object unimplemented: " + placement.id);
			}
		}

		player = new Player(document.playerX, document.playerY, terrainPhysics);

		add(entities);
		add(player);

		FlxG.camera.follow(player, PLATFORMER, 1.0);
		FlxG.camera.setScrollBoundsRect(0, 0, terrain.width, terrain.height, true);
		FlxG.worldBounds.set(0, 0, terrain.width, terrain.height);

		Global.levelName = document.levelName;
		Global.currentSong = document.music;

		if (!Global.restart && !editorPlaytest)
		{
			openSubState(new LevelIntro(FlxColor.BLACK));
		}
		else
		{
			Global.restart = false;
		}
	}

	override public function update(elapsed:Float)
	{
		super.update(elapsed);

		if (editorPlaytest && FlxG.keys.justPressed.ESCAPE)
		{
			FlxG.switchState(() -> new LevelEditorState(editorLevelPath, editorSavePath, editorPlaytestJson, editorHistory, editorCurrentFilePath));

			return;
		}

		if (particleEmitter != null)
		{
			particleEmitter.x = FlxG.camera.scroll.x;
		}
		
		FlxG.overlap(player, entities, collideEntities);
	}

	function collideEntities(player:Player, entity:FlxObject)
	{
		if (Std.isOfType(entity, Goal))
		{
			(cast entity).reach(player);
		}

		if (Std.isOfType(entity, Hazard))
		{
			player.damagePlayer(-1);
			(cast entity).touch();
		}


		if (Std.isOfType(entity, PowerUp))
		{
			(cast entity).touch();
			effectPlayer((cast entity).powerUpType);
		}
	}

	function effectPlayer(type: String) {
		// Controlling type
        switch type {
			case "Crystal":
				player.switchPlayerState("Crystal");
		}
	}

	function addLevelGradient(document:LevelDocument)
    {
        var parsedTop = FlxColor.fromString(document.gradientTop);
        var parsedBottom = FlxColor.fromString(document.gradientBottom);

        var topColor:FlxColor = parsedTop == null ? 0x8080FF : cast parsedTop;
        var bottomColor:FlxColor = parsedBottom == null ? FlxColor.WHITE : cast parsedBottom;

        levelGradient = FlxGradient.createGradientFlxSprite(FlxG.width, FlxG.height, [topColor, bottomColor], 1, 90);

        levelGradient.scrollFactor.set(0, 0);

        add(levelGradient);
    }
}
