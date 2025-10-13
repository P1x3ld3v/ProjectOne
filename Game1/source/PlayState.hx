package;

import flixel.*;
import flixel.group.FlxGroup;
import flixel.text.FlxText;
import flixel.text.FlxText.FlxTextBorderStyle;
import flixel.util.FlxTimer;
import flixel.graphics.FlxGraphic;
import flixel.util.FlxSpriteUtil;
import flixel.util.FlxColor;

class TileArt {
  public static var CELL:Int = 64;
  public static inline function fetchGraphic(path:String):FlxGraphic return FlxG.bitmap.add(path);

  public static function makeSprite(path:String):FlxSprite {
    var s = new FlxSprite();
    s.loadGraphic(fetchGraphic(path));
    s.setGraphicSize(CELL, CELL);
    s.updateHitbox();
    s.antialiasing = true;
    return s;
  }

  public static function makeBlack():FlxSprite {
    var s = new FlxSprite().makeGraphic(CELL, CELL, 0xff1f1f1f); 
    var inset = Std.int(CELL * 0.28);
    var inner = new FlxSprite().makeGraphic(CELL - 2*inset, CELL - 2*inset, 0xff2a2a2a);
    inner.x = inset; inner.y = inset;
    s.stamp(inner, inset, inset);
    s.antialiasing = true;
    return s;
  }

  public static function makeCheck():FlxSprite {
    var s = new FlxSprite().makeGraphic(CELL, CELL, 0xffe9c24a);
    var inset = Std.int(CELL * 0.28);
    var inner = new FlxSprite().makeGraphic(CELL - 2*inset, CELL - 2*inset, 0xffd7b23e);
    inner.x = inset; inner.y = inset;
    s.stamp(inner, inset, inset);
    s.antialiasing = true;
    return s;
  }
}

enum Dir { Up; Down; Left; Right; }

class SimplePlayer extends FlxSprite {
  public var pos:Int = 0;
  public var gems:Int = 0;
  public var checkpoint:Int = 0;

  var pathUp:String;
  var pathDown:String;
  var pathLeft:String;
  var pathRight:String;
  var curPath:String = null;
  var lastDir:Dir = Dir.Right;
  var renderSize:Int;

  public function new(pathUp:String, pathDown:String, pathLeft:String, pathRight:String, renderSize:Int) {
    super();
    this.pathUp = pathUp; this.pathDown = pathDown; this.pathLeft = pathLeft; this.pathRight = pathRight;
    this.renderSize = renderSize;

    ensureStrip(pathRight);
    animation.play("idle");
    antialiasing = true;
  }

  inline function ensureStrip(path:String) {
    if (curPath == path) return;

    var tmp = new FlxSprite().loadGraphic(TileArt.fetchGraphic(path));
    var fw = Std.int(tmp.width / 3);
    var fh = Std.int(tmp.height);
    loadGraphic(TileArt.fetchGraphic(path), true, fw, fh);

    animation.add("idle", [1], 0, false);
    animation.add("walk", [0, 1, 2], 8, true);

    setGraphicSize(renderSize, renderSize);
    updateHitbox();
    antialiasing = true;

    curPath = path;
  }

  inline function stripFor(d:Dir):String return switch d {
    case Dir.Up: pathUp; case Dir.Down: pathDown; case Dir.Left: pathLeft; case Dir.Right: pathRight;
  }

  public function startWalk(d:Dir) {
    lastDir = d;
    ensureStrip(stripFor(d));
    animation.play("walk");
  }

  public function playIdle(?d:Dir) {
    if (d != null) lastDir = d;
    ensureStrip(stripFor(lastDir));
    animation.play("idle");
  }
}

enum TileType { Red; Blue; Green; Black; Check; Neutral; }
inline function imax(a:Int,b:Int):Int return a>b?a:b;

class PlayState extends FlxState {
  
  public static inline var P_BLUE   = "assets/images/bluetile.png";
  public static inline var P_GREEN  = "assets/images/greentile.png";
  public static inline var P_RED    = "assets/images/redtile.png";
  public static inline var P_GRAY   = "assets/images/graytile.png"; 
  public static inline var P_RIGHT  = "assets/images/walkright.png";
  public static inline var P_LEFT   = "assets/images/walkleft.png";
  public static inline var P_UP     = "assets/images/walkup.png";
  public static inline var P_DOWN   = "assets/images/walkdown.png";

  public static inline var COLS:Int = 10;
  public static inline var ROWS:Int = 8;
  public static inline var LOOP_LEN:Int = 2*(COLS + ROWS) - 4;

  public static inline var BOARD_MARGIN:Int = 24;
  public static inline var SAFE_BOTTOM:Int  = 48;

  var X_PAD:Int;
  var Y_PAD:Int;

  public static inline var TARGET_GEMS:Int      = 10; 
  public static inline var CHECK_EVERY:Int      = 6;  
  public static inline var REGEN_EVERY_LAPS:Int = 0;
  public static inline var GO_GEM_BONUS:Int     = 0;

  var tiles:Array<TileType>;
  var tileSprites:FlxGroup;
  var players:Array<SimplePlayer>;
  var current:Int = 0;
  var lapCount:Int = 0;
  var rolling:Bool=false; var moving:Bool=false; var stepsLeft:Int=0; var moveTimer:Float=0;
  var gameOver:Bool=false;

  var hudPanel:FlxSprite;
  var hudP1:FlxText; var hudP2:FlxText; var hudTarget:FlxText;
  var hudTurnMid:FlxText; var hudRollMid:FlxText;

  inline function innerLeft()  return X_PAD + TileArt.CELL;
  inline function innerTop()   return Y_PAD + TileArt.CELL;
  inline function innerWidth() return (COLS - 2) * TileArt.CELL;
  inline function innerHeight()return (ROWS - 2) * TileArt.CELL;

  override public function create():Void {
    super.create();
    FlxG.mouse.visible = false;

    var availW = FlxG.width  - 2*BOARD_MARGIN;
    var availH = FlxG.height - 2*BOARD_MARGIN - SAFE_BOTTOM;
    var cellByW = Math.floor(availW / COLS);
    var cellByH = Math.floor(availH / ROWS);
    TileArt.CELL = Std.int(Math.max(16, Math.min(cellByW, cellByH)));

    var totalW = COLS * TileArt.CELL;
    var totalH = ROWS * TileArt.CELL;

    var desiredX = Std.int((FlxG.width  - totalW) * 0.5);
    var minLeft  = BOARD_MARGIN;
    var maxLeft  = FlxG.width - totalW - BOARD_MARGIN;
    if (maxLeft < minLeft) maxLeft = minLeft;
    X_PAD = Std.int(Math.max(minLeft, Math.min(desiredX, maxLeft)));

    var desiredY = Std.int((FlxG.height - totalH) * 0.5);
    var minTop   = BOARD_MARGIN;
    var maxTop   = FlxG.height - totalH - SAFE_BOTTOM;
    if (maxTop < minTop) maxTop = minTop;
    Y_PAD = Std.int(Math.max(minTop, Math.min(desiredY, maxTop)));

    tiles = makeLoopTiles();
    tileSprites = new FlxGroup(); add(tileSprites);
    drawBoard();

    players = [
      new SimplePlayer(P_UP, P_DOWN, P_LEFT, P_RIGHT, Std.int(TileArt.CELL*0.85)),
      new SimplePlayer(P_UP, P_DOWN, P_LEFT, P_RIGHT, Std.int(TileArt.CELL*0.85))
    ];
    for (p in players) { p.pos = 0; p.checkpoint = 0; add(p); }
    setPlayerXY(0); setPlayerXY(1);

    buildHud();
  }

  function buildHud():Void {
    var panelX = innerLeft() + 12;
    var panelY = innerTop() + 8;
    var panelW = innerWidth() - 24;
    var panelH = 100;

    hudPanel = new FlxSprite(panelX, panelY).makeGraphic(panelW, panelH, 0x99000000);
    add(hudPanel);
    var border = { color: 0xaa000000, thickness: 1, alpha: 1.0, pixelHinting: true };
    FlxSpriteUtil.drawRect(hudPanel, 0, 0, panelW, panelH, FlxColor.TRANSPARENT, border);

    var pad = 12;
    var usable = panelW - pad * 3;
    var leftW  = Std.int(usable * 0.62);
    var rightW = usable - leftW;

    var minLeft  = 320;
    var minRight = 160;
    var sumMin = minLeft + minRight;
    if (sumMin > usable) {
      var scale = usable / sumMin;
      minLeft  = Std.int(minLeft  * scale);
      minRight = usable - minLeft;
    }
    if (leftW < minLeft)  leftW  = minLeft;
    rightW = usable - leftW;
    if (rightW < minRight) { rightW = minRight; leftW = usable - rightW; }

    var leftX  = panelX + pad;
    var rightX = leftX  + leftW + pad;

    hudP1 = new FlxText(leftX, panelY + 8, leftW, "P1 Gems: 0", 18);
    hudP1.alignment = "left";
    hudP2 = new FlxText(leftX, panelY + 36, leftW, "P2 Gems: 0", 18);
    hudP2.alignment = "left";
    hudTarget = new FlxText(rightX, panelY + 20, rightW, "Target: " + TARGET_GEMS, 18);
    hudTarget.alignment = "right";

    for (t in [hudP1, hudP2, hudTarget]) {
      t.setBorderStyle(FlxTextBorderStyle.OUTLINE, FlxColor.BLACK, 2);
      t.color = FlxColor.WHITE;
      t.scrollFactor.set(0, 0);
      add(t);
    }

    var centerW = innerWidth() - 40;
    var centerX = innerLeft() + 20;
    var centerY = innerTop() + Std.int(innerHeight() * 0.5) - 18;
    hudTurnMid = new FlxText(centerX, centerY, centerW, turnText(), 22);
    hudTurnMid.alignment = "center";
    hudTurnMid.setBorderStyle(FlxTextBorderStyle.OUTLINE, FlxColor.BLACK, 2);
    add(hudTurnMid);

    hudRollMid = new FlxText(centerX, centerY + 32, centerW, "Press SPACE to roll", 22);
    hudRollMid.alignment = "center";
    hudRollMid.setBorderStyle(FlxTextBorderStyle.OUTLINE, FlxColor.BLACK, 2);
    add(hudRollMid);
  }

  override public function update(elapsed:Float):Void {
    super.update(elapsed);
    if (FlxG.keys.justPressed.R) FlxG.switchState(PlayState.new);
    if (!gameOver && !rolling && !moving && FlxG.keys.justPressed.SPACE) beginRoll();
    if (moving) stepMove(elapsed);
  }

  function beginRoll():Void {
    rolling = true; hudRollMid.text = "Rolling...";
    var t = new FlxTimer();
    t.start(0.06, function(_){
      var n = FlxG.random.int(1,6); stepsLeft = n;
      hudRollMid.text = "Player " + (current+1) + " rolled " + n;
    }, 10);
    new FlxTimer().start(0.06*10, function(_){
      rolling = false; moving = true; moveTimer = 0;
    });
  }

  function stepMove(dt:Float):Void {
    moveTimer += dt; if (moveTimer < 0.14) return; moveTimer = 0;
    var pl = players[current];

    if (stepsLeft > 0) {
      var old = pl.pos;
      var next = (pl.pos + 1) % LOOP_LEN;
      pl.startWalk(dirFromDelta(old, next));
      pl.pos = next;
      setPlayerXY(current);
      stepsLeft--;

      if (pl.pos == 0 && old != 0 && GO_GEM_BONUS > 0) pl.gems += GO_GEM_BONUS;
    }

    if (stepsLeft == 0) onLand();
  }

  function onLand():Void {
    moving = false; var pl = players[current]; pl.playIdle();
    applyTile(tiles[pl.pos], pl);

    if (pl.gems >= TARGET_GEMS) {
      hudTurnMid.text = "Player " + (current+1) + " wins!";
      hudRollMid.text = "Press R to restart";
      gameOver = true;
      return;
    }

    current = 1 - current; hudTurnMid.text = turnText(); hudRollMid.text = "Press SPACE to roll";
  }

  function applyTile(tile:TileType, pl:SimplePlayer):Void {
    switch (tile) {
      case TileType.Blue:
        pl.gems += 1;
      case TileType.Red:
        pl.gems = (pl.gems > 0) ? (pl.gems - 1) : 0;
      case TileType.Green:
        pl.gems += 1;
      case TileType.Black:
        var target = (pl.pos - 2 + LOOP_LEN) % LOOP_LEN;
        var dir = dirFromDelta(pl.pos, target);
        pl.pos = target; pl.startWalk(dir); setPlayerXY(current); pl.playIdle();
      case TileType.Check, TileType.Neutral:
    }
    hudP1.text = "P1 Gems: " + players[0].gems;
    hudP2.text = "P2 Gems: " + players[1].gems;
  }

  function makeLoopTiles():Array<TileType> {
    var arr = [for (_ in 0...LOOP_LEN) TileType.Neutral];
    arr[0] = TileType.Check;

    for (i in 1...LOOP_LEN) {
      var r = FlxG.random.float();
      arr[i] =
        (r < 0.05) ? TileType.Black :
        (r < 0.14) ? TileType.Red   :
        (r < 0.24) ? TileType.Green :
        (r < 0.70) ? TileType.Blue  :
                     TileType.Neutral;
    }

    for (i in 0...LOOP_LEN) {
      var t = arr[i];
      if (t == TileType.Check || t == TileType.Neutral) continue;
      var i1 = (i + 1) % LOOP_LEN;
      var i2 = (i + 2) % LOOP_LEN;
      if (arr[i1] == t && arr[i2] == t) arr[i1] = TileType.Blue;
    }

    var start = 0;
    while (start < LOOP_LEN) {
      var found = false;
      for (j in 0...CHECK_EVERY) {
        var idx = (start + j) % LOOP_LEN;
        if (arr[idx] == TileType.Blue) { found = true; break; }
      }
      if (!found) {
        var cands = new Array<Int>();
        for (j in 0...CHECK_EVERY) {
          var idx2 = (start + j) % LOOP_LEN;
          if (arr[idx2] != TileType.Check) cands.push(idx2);
        }
        if (cands.length > 0) arr[cands[FlxG.random.int(0, cands.length-1)]] = TileType.Blue;
      }
      start += CHECK_EVERY;
    }

    spreadBlacks(arr);

    return arr;
  }

  function spreadBlacks(arr:Array<TileType>):Void {
    final END_BAND_FRACTION:Float = 0.25; 
    var band = Std.int(LOOP_LEN * END_BAND_FRACTION);
    if (band <= 0) return;
    var endStart = LOOP_LEN - band;

    inline function neighborsAreBlack(idx:Int):Bool {
      var p = (idx - 1 + LOOP_LEN) % LOOP_LEN;
      var n = (idx + 1) % LOOP_LEN;
      return (arr[p] == TileType.Black) || (arr[n] == TileType.Black);
    }

    var blacks = new Array<Int>();
    var blacksInBand = new Array<Int>();
    for (i in 0...LOOP_LEN) {
      if (arr[i] == TileType.Black) {
        blacks.push(i);
        if (i >= endStart) blacksInBand.push(i);
      }
    }

    var dst = new Array<Int>();
    for (i in 1...endStart) if (arr[i] != TileType.Check && arr[i] != TileType.Black) dst.push(i);
    if (dst.length == 0) return;

    var safeDst = new Array<Int>();
    for (i in dst) if (!neighborsAreBlack(i)) safeDst.push(i);

    for (src in blacksInBand) {
      var pool = (safeDst.length > 0) ? safeDst : dst;
      if (pool.length == 0) break;

      var pick = pool[FlxG.random.int(0, pool.length - 1)];
      arr[pick] = TileType.Black;
      arr[src]  = TileType.Blue;

      pool.remove(pick); dst.remove(pick); safeDst.remove(pick);
    }

    var hasEarlyBlack = false;
    for (i in 1...endStart) if (arr[i] == TileType.Black) { hasEarlyBlack = true; break; }
    if (!hasEarlyBlack) {

      var pool2 = (safeDst.length > 0) ? safeDst : dst;
      if (pool2.length > 0) {
        var pick2 = pool2[FlxG.random.int(0, pool2.length - 1)];
        arr[pick2] = TileType.Black;

        for (i in endStart...LOOP_LEN) if (arr[i] == TileType.Black) { arr[i] = TileType.Blue; break; }
      }
    }
  }

  function drawBoard():Void {
    tileSprites.clear();
    for (i in 0...LOOP_LEN) {
      var cell = loopIndexToCell(i);
      var x = X_PAD + cell.cx * TileArt.CELL;
      var y = Y_PAD + cell.cy * TileArt.CELL;

      var s:FlxSprite = switch (tiles[i]) {
        case TileType.Blue:    TileArt.makeSprite(P_BLUE);
        case TileType.Red:     TileArt.makeSprite(P_RED);
        case TileType.Green:   TileArt.makeSprite(P_GREEN);
        case TileType.Black:   TileArt.makeBlack();     
        case TileType.Check:   TileArt.makeCheck();
        case TileType.Neutral: TileArt.makeSprite(P_GRAY);
      }
      s.x = x; s.y = y; tileSprites.add(s);

      var frame = new FlxSprite(x, y).makeGraphic(TileArt.CELL, TileArt.CELL, 0x00000000);
      var border = { color: 0xff6e6e6e, thickness: 1, alpha: 1.0, pixelHinting: true };
      FlxSpriteUtil.drawLine(frame, 0, 0, TileArt.CELL-1, 0, border);
      FlxSpriteUtil.drawLine(frame, TileArt.CELL-1, 0, TileArt.CELL-1, TileArt.CELL-1, border);
      FlxSpriteUtil.drawLine(frame, TileArt.CELL-1, TileArt.CELL-1, 0, TileArt.CELL-1, border);
      FlxSpriteUtil.drawLine(frame, 0, TileArt.CELL-1, 0, 0, border);
      frame.alpha = 0.6; add(frame);
    }
  }

  function loopIndexToCell(i:Int):{cx:Int, cy:Int} {
    var nTop    = COLS;
    var nRight  = ROWS - 1;
    var nBottom = COLS - 1;

    if (i < nTop)        return { cx: i,              cy: 0 };
    i -= nTop;
    if (i < nRight)      return { cx: COLS - 1,       cy: i + 1 };
    i -= nRight;
    if (i < nBottom)     return { cx: (COLS - 2) - i, cy: ROWS - 1 };
    i -= nBottom;
    return { cx: 0, cy: (ROWS - 2) - i + 1 };
  }

  inline function dirFromDelta(oldPos:Int, newPos:Int):Dir {
    var a = loopIndexToCell(oldPos);
    var b = loopIndexToCell(newPos);
    if (b.cx > a.cx) return Dir.Right;
    if (b.cx < a.cx) return Dir.Left;
    if (b.cy > a.cy) return Dir.Down;
    return Dir.Up;
  }

  function setPlayerXY(idxPlayer:Int):Void {
    var p = players[idxPlayer];
    var cell = loopIndexToCell(p.pos);

    var x0 = X_PAD + cell.cx * TileArt.CELL;
    var y0 = Y_PAD + cell.cy * TileArt.CELL;

    var inset = Std.int(TileArt.CELL * 0.08);
    var pw = Std.int(p.width);
    var ph = Std.int(p.height);

    var px:Int;
    var py:Int;

    var onTop    = (cell.cy == 0);
    var onBottom = (cell.cy == ROWS - 1);
    var onLeft   = (cell.cx == 0);
    var onRight  = (cell.cx == COLS - 1);

    if (onTop) {
      px = x0 + (idxPlayer == 0 ? inset : (TileArt.CELL - pw - inset));
      py = y0 + inset;
    } else if (onRight) {
      px = x0 + (TileArt.CELL - pw - inset);
      py = y0 + (idxPlayer == 0 ? inset : (TileArt.CELL - ph - inset));
    } else if (onBottom) {
      px = x0 + (idxPlayer == 0 ? inset : (TileArt.CELL - pw - inset));
      py = y0 + (TileArt.CELL - ph - inset);
    } else if (onLeft) {
      px = x0 + inset;
      py = y0 + (idxPlayer == 0 ? inset : (TileArt.CELL - ph - inset));
    } else {
      px = x0 + inset;
      py = y0 + inset;
    }

    p.setPosition(px, py);
  }

  inline function turnText():String return "Player " + (current+1) + "'s turn";
}
