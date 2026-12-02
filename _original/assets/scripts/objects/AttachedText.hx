import funkin.graphics.FunkinSprite;

class AttachedText extends FunkinText
{
	public var sprTracker:FlxSprite;
	public var xAdd:Float = 0;
	public var yAdd:Float = 0;

	public var trackStyle:String = "pos";
	public var angleAdd:Float = 0;
	public var alphaMult:Float = 1;

	public var copyPos:Bool = true;
	public var copyAngle:Bool = true;
	public var copyAlpha:Bool = true;
	public var copyVisible:Bool = false;
	public var copyCameras:Bool = false;
	public var copyColor:Bool = false;

	public function new(X:Float = 0, Y:Float = 0, FieldWidth:Float = 0, ?Text:String, Size:Int = 8, EmbeddedFont:Bool = true)
	{
		super(X, Y, FieldWidth, Text, Size, EmbeddedFont);
	}

	public function update(elapsed:Float)
	{
		super.update(elapsed);
		if (sprTracker != null)
		{
			if (copyPos)
				switch(trackStyle)
				{
					case "offset":
						setPosition(sprTracker.x, sprTracker.y);
						offset.set(-xAdd, -yAdd);
					default:
						setPosition(sprTracker.x + xAdd, sprTracker.y + yAdd);
				}
			// scrollFactor.set(sprTracker.scrollFactor.x, sprTracker.scrollFactor.y);

			if (copyAngle)
				angle = sprTracker.angle + angleAdd;

			if (copyAlpha)
				alpha = sprTracker.alpha * alphaMult;

			if (copyVisible)
				visible = sprTracker.visible;

			if (copyCameras)
				cameras = sprTracker.cameras;

			if (copyColor)
				color = sprTracker.color;
		}
	}
}
