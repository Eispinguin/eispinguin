//  Eispinguin
//  Copyright (C) 2026 AnatolyStev
//                2026 Vaesea <sophieballvaesea@proton.me>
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

package characters;

import Settings.KeyBinding;
import collision.TerrainPhysics;
import editor.LevelEditorState;
import eispinguin.EPSprite;
import flixel.FlxG;
import flixel.input.keyboard.FlxKey;

class Player extends EPSprite
{
    // Movement Keys
    #if sys
    public var duckKey = FlxKey.fromString(KeyBinding.keyBindings["duck"]);
    public var moveRightKey = FlxKey.fromString(KeyBinding.keyBindings["moveRight"]);
    public var moveLeftKey = FlxKey.fromString(KeyBinding.keyBindings["moveLeft"]);
    public var jumpKey = FlxKey.fromString(KeyBinding.keyBindings["jump"]);
    public var jumpHeldKey = FlxKey.fromString(KeyBinding.keyBindings["jumpHeld"]);
    #else
    public var duckKey = FlxKey.DOWN;
    public var moveRightKey = FlxKey.RIGHT;
    public var moveLeftKey = FlxKey.LEFT;
    public var jumpKey = FlxKey.SPACE;
    public var jumpHeldKey = FlxKey.SPACE;
    #end
    // Movement
    public var walkSpeed:Float = 200;
    public var duckWalkSpeed:Float = 100;
    public var groundAcceleration:Float = 900;
    public var groundDeceleration:Float = 1100;
    public var jumpSpeed:Float = 500;
    public var jumpCutMultiplier:Float = 0.45;
    var jumpWasHeld:Bool = false;
    var jumpCutApplied:Bool = false;
    var skidThreshold:Float = 150;
    var skidMultiplier:Float = 0.75;

    // Ducking
    var standingHeight:Int = 18;
    var duckingHeight:Int = 11;

    var isDucking:Bool = false;

    // Timers (don't change!)
    var coyoteTimer:Float = 0;
    var jumpBufferTimer:Float = 0;
    var skidTimer:Float = 0;

    // Times
    public var coyoteDuration:Float = 0.15;
    public var jumpBufferDuration:Float = 0.2;
    public var skidDuration:Float = 0.2;

    // Direction
    public var moveDirection:Int = 0;
    public var faceDirection:Int = 1;

    public function new(x:Float, y:Float, physics:TerrainPhysics)
    {
        super(x, y, physics);

        loadGraphic("assets/images/characters/eispe.png", true, 15, 25);
        animation.add("stand", [0], 15.0, false);
        animation.add("walk", [1, 2, 3, 4, 5, 6, 7, 8], 15.0, true);
        animation.add("duck", [9], 15.0, false);
        animation.add("jump", [10], 15.0, false);
        animation.add("skid", [11], 15.0, false);

        setSize(8, standingHeight);
        offset.set(4, 7);

        onGround = physics.isGrounded(this, 2);
    }

    override public function updateMovement(elapsed:Float)
    {
        super.updateMovement(elapsed);

        // Timers below!

        if (skidTimer > 0)
        {
            skidTimer -= elapsed;
        }

        // Movement below!

        if (y > Global.PS.terrain.height)
        {
            killPlayer();
        }

        moveDirection = 0;

        if (FlxG.keys.anyPressed([moveLeftKey]))
        {
            moveDirection = -1;
            faceDirection = -1;
            flipX = true;
        }

        if (FlxG.keys.anyPressed([moveRightKey]))
        {
            moveDirection = 1;
            faceDirection = 1;
            flipX = false;
        }

        var targetVelocityX = isDucking ? moveDirection * duckWalkSpeed : moveDirection * walkSpeed;

        if (moveDirection != 0)
        {
            velocityX = approach(velocityX, targetVelocityX, groundAcceleration * elapsed);
        }
        else
        {
            velocityX = approach(velocityX, 0, groundDeceleration * elapsed);
        }

        var touchingGround = physics.isGrounded(this, 2); // what

        if (FlxG.keys.anyPressed([duckKey]) && touchingGround)
        {
            setDucking(true);
        }
        else if (!FlxG.keys.anyPressed([duckKey]) && isDucking)
        {
            setDucking(false);
        }

        touchingGround = physics.isGrounded(this, 2);

        if (touchingGround && ((velocityX > 0 && moveDirection == -1) || (velocityX < 0 && moveDirection == 1)))
        {
            if (Math.abs(velocityX) > skidThreshold)
            {
                velocityX = approach(velocityX, 0, (groundDeceleration * skidMultiplier) * elapsed);

                if (skidTimer <= 0)
                {
                    skidTimer = skidDuration;
                }
            }
        }

        if (touchingGround)
        {
            coyoteTimer = coyoteDuration;
        }
        else if (coyoteTimer > 0)
        {
            coyoteTimer -= elapsed;

            if (coyoteTimer < 0)
            {
                coyoteTimer = 0;
            }
        }

        var jumpHeld:Bool = FlxG.keys.anyPressed([jumpHeldKey]);
        var jumpPressed:Bool = FlxG.keys.anyJustPressed([jumpKey]);

        if (jumpPressed)
        {
            jumpBufferTimer = jumpBufferDuration;
        }
        else if (jumpBufferTimer > 0)
        {
            jumpBufferTimer -= elapsed;

            if (jumpBufferTimer < 0)
            {
                jumpBufferTimer = 0;
            }
        }

        if (jumpBufferTimer > 0 && coyoteTimer > 0)
        {
            velocityY = -jumpSpeed;

            jumpBufferTimer = 0;
            coyoteTimer = 0;

            jumpCutApplied = false;

            if (!jumpHeld)
            {
                velocityY *= jumpCutMultiplier;
                jumpCutApplied = true;
            }
        }

        if (jumpWasHeld && !jumpHeld && velocityY < 0 && !jumpCutApplied)
        {
            velocityY *= jumpCutMultiplier;

            jumpCutApplied = true;
        }

        jumpWasHeld = jumpHeld;
    }

    override public function updateAfterPhysics(elapsed:Float):Void
    {
        walkingIntoWall = touchingWall && moveDirection != 0;

        if (onGround)
        {
            coyoteTimer = coyoteDuration;
        }

        animate();
    }

    function animate()
    {
        if (isDucking)
        {
            playAnimation("duck");
            return;
        }

        if (onGround)
        {
            if (skidTimer > 0)
            {
                playAnimation("skid");
            }
            else
            {
                if (velocityX == 0 || walkingIntoWall)
                {
                    playAnimation("stand");
                }
                else if (velocityX != 0 && !walkingIntoWall)
                {
                    playAnimation("walk");
                }
            }
        }
        else
        {
            playAnimation("jump");
        }
    }

    public function killPlayer()
    {
        if (Global.PS.editorPlaytest)
        {
            FlxG.switchState(() -> new LevelEditorState(Global.PS.editorLevelPath, Global.PS.editorSavePath, Global.PS.editorPlaytestJson, Global.PS.editorHistory, Global.PS.editorCurrentFilePath));
            return;
        }

        Global.restart = true;
        FlxG.resetState();
    }

    function setDucking(ducking:Bool)
    {
        if (isDucking == ducking)
        {
            return;
        }

        var feetY = y + height;

        if (ducking)
        {
            setSize(8, duckingHeight);
            offset.set(4, 14);

            y = feetY - duckingHeight;

            isDucking = true;
        }
        else
        {
            var standingY = feetY - standingHeight;

            if (!physics.canOccupy(x, standingY, width, standingHeight))
            {
                return;
            }

            setSize(8, standingHeight);
            offset.set(4, 7);

            y = standingY;

            isDucking = false;
        }
    }
}
