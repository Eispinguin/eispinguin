//  Eispinguin
//  Copyright (C) 2026 AnatolyStev
//                2026 Vaesea <sophieballvaesea@proton.me>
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

package characters;

import collision.TerrainManager;
import collision.TerrainPhysics;
import editor.LevelEditorState;
import eispinguin.EPSprite;
import flixel.FlxG;

class Enemy extends EPSprite
{
    // Movement
    public var walkSpeed:Float = 200;
    public var groundAcceleration:Float = 900;
    public var groundDeceleration:Float = 1100;  

    var standingHeight:Int = 18;

    // Direction
    public var moveDirection:Int = -1;
    public var faceDirection:Int = -1;


    public function new(x:Float, y:Float, physics:TerrainPhysics)
    {
        super(x, y, physics);

        loadGraphic("assets/images/characters/eispe.png", true, 15, 25);
        animation.add("stand", [0], 15.0, false);
        animation.add("walk", [1, 2, 3, 4, 5, 6, 7, 8], 15.0, true);

        setSize(8, standingHeight);
        offset.set(4, 7);

        onGround = physics.isGrounded(this, 2);
    }

    override public function updateMovement(elapsed:Float)
    {

        super.updateMovement(elapsed);

        // Movement below!

        if (y > Global.PS.terrain.height)
        {
            this.kill();
        } 

        if (touchingWall)
        {
        moveDirection *= -1;
        }


        var targetVelocityX = moveDirection * walkSpeed / 2.0;

        if (moveDirection != 0)
        {
            velocityX = approach(velocityX, targetVelocityX, groundAcceleration * elapsed);
        }
        else
        {
            velocityX = approach(velocityX, 0, groundDeceleration * elapsed);
        }

        var touchingGround = physics.isGrounded(this, 2); // what

        touchingGround = physics.isGrounded(this, 2);
        faceDirection = moveDirection;
        flipX = faceDirection < 0;


        if (touchingGround)
        {
            var probeX = moveDirection > 0 ? x + width + 1 : x - 1;
            var groundY = physics.findGround(probeX, y + height, 35);

            if (groundY < 0)
            {
                moveDirection *= -1;
            }
        }
        
    }

    override public function updateAfterPhysics(elapsed:Float):Void
    {
        walkingIntoWall = touchingWall && moveDirection != 0;

        animate();
    }

    function animate()
    {

        if (onGround)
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
}