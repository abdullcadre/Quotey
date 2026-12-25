B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.7
@EndOfDesignText@
'Draws the post. The preview and the exported image use the same code:
'the layout is always computed in export pixels and then scaled to the canvas.
Sub Class_Globals
	Private xui As XUI
	Private mDensity As Float
	Private mPhoto As B4XBitmap
	Private mPhotoSmall As B4XBitmap
	Private mHasPhoto As Boolean
	Private mAvatar As B4XBitmap
	Private mHasAvatar As Boolean
	Private mFonts As List
	'cached background
	Private mBackKey As String
	Private mBack As B4XBitmap
	Private mPhotoVersion As Int
	'cached avatar in the size it is drawn
	Private mAvatarSized As B4XBitmap
	Private mAvatarSizedD As Int
	'cached layout, in export pixels
	Private mLayoutKey As String
	Private mLines As List
	Private mTextPx As Float
	Private mCardW As Float
	Private mCardH As Float
	'card position from the last Draw, in canvas pixels
	Private mCardRect As B4XRect
	Type FontPair (Caption As String, Regular As Typeface, Bold As Typeface)
End Sub

Public Sub Initialize
	mDensity = 1000dip / 1000
	mFonts.Initialize
	Dim interBold As Typeface = Typeface.LoadFromAssets("inter-bold.ttf")
	AddFont("Inter", Typeface.LoadFromAssets("inter-regular.ttf"), interBold)
	AddFont("Inter Black", Typeface.LoadFromAssets("inter-black.ttf"), Typeface.LoadFromAssets("inter-black.ttf"))
	AddFont("Condensed", Typeface.LoadFromAssets("roboto-condensed.ttf"), Typeface.LoadFromAssets("roboto-boldcondensed.ttf"))
	AddFont("Serif", Typeface.SERIF, Typeface.CreateNew(Typeface.SERIF, Typeface.STYLE_BOLD))
	AddFont("Mono", Typeface.MONOSPACE, Typeface.CreateNew(Typeface.MONOSPACE, Typeface.STYLE_BOLD))
	mLines.Initialize
	mCardRect.Initialize(0, 0, 0, 0)
End Sub

Private Sub AddFont(Caption As String, Regular As Typeface, Bold As Typeface)
	Dim fp As FontPair
	fp.Initialize
	fp.Caption = Caption
	fp.Regular = Regular
	fp.Bold = Bold
	mFonts.Add(fp)
End Sub

Public Sub getFonts As List
	Return mFonts
End Sub

Public Sub getHasPhoto As Boolean
	Return mHasPhoto
End Sub

Public Sub getHasAvatar As Boolean
	Return mHasAvatar
End Sub

Public Sub AvatarPicture As B4XBitmap
	Return mAvatar
End Sub

Public Sub getCardRect As B4XRect
	Return mCardRect
End Sub

Public Sub UseBackPhoto(Bmp As B4XBitmap)
	mPhoto = Bmp
	mPhotoSmall = Bmp.Resize(900, 900, True)
	mHasPhoto = True
	mPhotoVersion = mPhotoVersion + 1
End Sub

Public Sub UseAvatar(Bmp As B4XBitmap)
	mAvatar = Bmp
	mHasAvatar = True
	mAvatarSizedD = 0
End Sub

Public Sub RemoveAvatar
	mHasAvatar = False
	mAvatarSizedD = 0
End Sub

'How far the photo extends beyond the canvas, in canvas pixels. Used to convert a drag into a crop position.
Public Sub PhotoOverflow(W As Float, H As Float, State As PostState) As Float()
	If mHasPhoto = False Then Return Array As Float(0, 0)
	Dim fit As Float = Max(W / mPhotoSmall.Width, H / mPhotoSmall.Height) * State.PhotoZoom / 100
	Return Array As Float(mPhotoSmall.Width * fit - W, mPhotoSmall.Height * fit - H)
End Sub

'Full size image, ready to be saved.
Public Sub Export(State As PostState) As B4XBitmap
	Dim size() As Int = Ui.FormatSize(State.FormatIndex)
	Dim pnl As B4XView = xui.CreatePanel("")
	pnl.SetLayoutAnimated(0, 0, 0, size(0), size(1))
	Dim cvs As B4XCanvas
	cvs.Initialize(pnl)
	Draw(cvs, size(0), size(1), State, True)
	cvs.Invalidate
	Dim res As B4XBitmap = cvs.CreateBitmap
	cvs.Release
	Return res
End Sub

Public Sub Draw(cvs As B4XCanvas, W As Int, H As Int, State As PostState, FullQuality As Boolean)
	Dim size() As Int = Ui.FormatSize(State.FormatIndex)
	Dim refW As Float = size(0)
	Dim refH As Float = size(1)
	Dim k As Float = W / refW

	Dim full As B4XRect
	full.Initialize(0, 0, W, H)
	cvs.DrawBitmap(BuildBackground(W, H, State, FullQuality), full)

	UpdateLayout(cvs, refW, refH, State)

	'keep the card inside the image
	Dim cardLeft As Float = Clamp(State.CardX * refW - mCardW / 2, 0, refW - mCardW)
	Dim cardTop As Float = Clamp(State.CardY * refH - mCardH / 2, 0, refH - mCardH)
	mCardRect.Initialize(cardLeft * k, cardTop * k, (cardLeft + mCardW) * k, (cardTop + mCardH) * k)

	Dim colors1() As Int = Ui.CardColors
	Dim cardBase As Int = colors1(State.CardColor)
	If State.CardOpacity > 0 Then
		Dim fill As Int = Ui.WithAlpha(cardBase, State.CardOpacity * 255 / 100)
		If State.CardRadius > 0 Then
			Dim shape As B4XPath
			shape.InitializeRoundedRect(mCardRect, State.CardRadius * k)
			cvs.DrawPath(shape, fill, True, 0)
		Else
			cvs.DrawRect(mCardRect, fill, True, 0)
		End If
	End If

	Dim ink As Int = InkColor(State, cardBase)
	Dim soft As Int = Ui.WithAlpha(ink, 170)
	Select State.PostStyle
		Case 1
			DrawQuote(cvs, cardLeft, cardTop, k, State, ink, soft)
		Case 2
			DrawPoster(cvs, cardLeft, cardTop, k, State, ink)
		Case Else
			DrawPost(cvs, cardLeft, cardTop, k, State, ink, soft)
	End Select
End Sub

Private Sub InkColor(State As PostState, CardBase As Int) As Int
	If State.TextTone = 1 Then Return 0xFFFFFFFF
	If State.TextTone = 2 Then Return 0xFF14171C
	If State.CardOpacity >= 40 And Ui.Luminance(CardBase) > 140 Then Return 0xFF14171C
	Return 0xFFFFFFFF
End Sub

#Region Layout
'Finds the largest text size, up to the chosen one, that fits the image.
Private Sub UpdateLayout(cvs As B4XCanvas, RefW As Float, RefH As Float, State As PostState)
	Dim key As String = State.PostStyle & "|" & State.FontIndex & "|" & State.TextSize & "|" & State.FormatIndex & "|" & State.Message
	If key = mLayoutKey Then Return
	mLayoutKey = key
	mCardW = Min(RefW * 0.88, 1240)
	Dim textW As Float = mCardW - 2 * PadX(State)
	mTextPx = State.TextSize
	Dim tf As Typeface = MessageFont(State)
	Do While True
		mLines = WrapText(cvs, State.Message, tf, mTextPx, textW)
		mCardH = ExtraHeight(State) + mLines.Size * LineHeight(State)
		If mCardH <= RefH * 0.96 Or mTextPx <= 14 Then Exit
		mTextPx = Max(14, mTextPx * 0.93)
	Loop
End Sub

Private Sub PadX(State As PostState) As Float
	If State.PostStyle = 0 Then Return 48
	If State.PostStyle = 1 Then Return 72
	Return 76
End Sub

'Card height without the message.
Private Sub ExtraHeight(State As PostState) As Float
	Select State.PostStyle
		Case 1
			Return 330
		Case 2
			Return 196
		Case Else
			Return 48 + 108 + 34 + 48
	End Select
End Sub

Private Sub LineHeight(State As PostState) As Float
	If State.PostStyle = 2 Then Return mTextPx * 1.2
	Return mTextPx * 1.38
End Sub

Private Sub MessageFont(State As PostState) As Typeface
	Dim fp As FontPair = mFonts.Get(State.FontIndex)
	If State.PostStyle = 2 Then Return fp.Bold
	Return fp.Regular
End Sub

'Px is in canvas pixels, B4XFont sizes are in density independent units.
Private Sub PxFont(tf As Typeface, Px As Float) As B4XFont
	Return xui.CreateFont(tf, Px / mDensity)
End Sub

Private Sub WrapText(cvs As B4XCanvas, Text As String, tf As Typeface, Px As Float, MaxW As Float) As List
	Dim res As List
	res.Initialize
	Dim fnt As B4XFont = PxFont(tf, Px)
	For Each para As String In Regex.Split("\r?\n", Text)
		Dim line As String = ""
		For Each word As String In Regex.Split(" +", para)
			If word = "" Then Continue
			Dim candidate As String = word
			If line <> "" Then candidate = line & " " & word
			If cvs.MeasureText(candidate, fnt).Width <= MaxW Then
				line = candidate
			Else
				If line <> "" Then res.Add(line)
				line = BreakWord(cvs, word, fnt, MaxW, res)
			End If
		Next
		res.Add(line)
	Next
	Return res
End Sub

'Splits a word that is wider than a line. Full lines go to Target, the rest is returned.
Private Sub BreakWord(cvs As B4XCanvas, Word As String, fnt As B4XFont, MaxW As Float, Target As List) As String
	Dim rest As String = Word
	Do While rest.Length > 1 And cvs.MeasureText(rest, fnt).Width > MaxW
		Dim n As Int = rest.Length - 1
		Do While n > 1 And cvs.MeasureText(rest.SubString2(0, n), fnt).Width > MaxW
			n = n - 1
		Loop
		'do not cut an emoji in half
		Dim code As Int = Asc(rest.CharAt(n - 1))
		If code >= 0xD800 And code <= 0xDBFF Then
			If n > 1 Then n = n - 1 Else n = n + 1
		End If
		If n >= rest.Length Then Exit
		Target.Add(rest.SubString2(0, n))
		rest = rest.SubString(n)
	Loop
	Return rest
End Sub
#End Region

#Region Styles
Private Sub DrawPost(cvs As B4XCanvas, L As Float, T1 As Float, k As Float, State As PostState, Ink As Int, Soft As Int)
	Dim fp As FontPair = mFonts.Get(0)
	Dim pad As Float = 48
	Dim d As Float = 108
	DrawAvatar(cvs, (L + pad) * k, (T1 + pad) * k, d * k, State)
	Dim nameX As Float = L + pad + d + 26
	Dim nameMax As Float = mCardW - pad * 2 - d - 26
	If State.Verified Then nameMax = nameMax - 52
	Dim nameFont As B4XFont = PxFont(fp.Bold, 40 * k)
	Dim shown As String = Ellipsize(cvs, State.DisplayName, nameFont, nameMax * k)
	cvs.DrawText(shown, nameX * k, (T1 + pad + 46) * k, nameFont, Ink, "LEFT")
	If State.Verified Then
		Dim nameW As Float = 0
		If shown <> "" Then nameW = cvs.MeasureText(shown, nameFont).Width
		DrawBadge(cvs, nameX * k + nameW + 30 * k, (T1 + pad + 32) * k, 17 * k)
	End If
	Dim handleFont As B4XFont = PxFont(fp.Regular, 32 * k)
	cvs.DrawText(Ellipsize(cvs, State.Handle, handleFont, (mCardW - pad * 2 - d - 26) * k), nameX * k, (T1 + pad + 92) * k, handleFont, Soft, "LEFT")
	DrawMessage(cvs, L + pad, T1 + pad + d + 34, mCardW - 2 * pad, k, State, Ink)
End Sub

Private Sub DrawQuote(cvs As B4XCanvas, L As Float, T1 As Float, k As Float, State As PostState, Ink As Int, Soft As Int)
	Dim fp As FontPair = mFonts.Get(0)
	Dim serif As FontPair = mFonts.Get(3)
	Dim cx As Float = L + mCardW / 2
	cvs.DrawText(Chr(0x201C), cx * k, (T1 + 196) * k, PxFont(serif.Bold, 210 * k), Ui.ACCENT, "CENTER")
	DrawMessage(cvs, L + 72, T1 + 140, mCardW - 144, k, State, Ink)
	Dim y As Float = T1 + mCardH - 190 + 44
	cvs.DrawLine((cx - 36) * k, y * k, (cx + 36) * k, y * k, Ui.ACCENT, Max(1, 5 * k))
	Dim nameFont As B4XFont = PxFont(fp.Bold, 36 * k)
	Dim shown As String = Ellipsize(cvs, State.DisplayName, nameFont, (mCardW - 200) * k)
	cvs.DrawText(shown, cx * k, (y + 58) * k, nameFont, Ink, "CENTER")
	If State.Verified And shown <> "" Then
		DrawBadge(cvs, cx * k + cvs.MeasureText(shown, nameFont).Width / 2 + 28 * k, (y + 45) * k, 15 * k)
	End If
	Dim handleFont As B4XFont = PxFont(fp.Regular, 28 * k)
	cvs.DrawText(Ellipsize(cvs, State.Handle, handleFont, (mCardW - 144) * k), cx * k, (y + 100) * k, handleFont, Soft, "CENTER")
End Sub

Private Sub DrawPoster(cvs As B4XCanvas, L As Float, T1 As Float, k As Float, State As PostState, Ink As Int)
	Dim fp As FontPair = mFonts.Get(0)
	Dim bar As B4XRect
	bar.Initialize((L + 40) * k, (T1 + 60) * k, (L + 50) * k, (T1 + mCardH - 60) * k)
	cvs.DrawRect(bar, Ui.ACCENT, True, 0)
	DrawMessage(cvs, L + 76, T1 + 56, mCardW - 152, k, State, Ink)
	Dim handleFont As B4XFont = PxFont(fp.Bold, 32 * k)
	cvs.DrawText(Ellipsize(cvs, State.Handle, handleFont, (mCardW - 152) * k), (L + 76) * k, (T1 + mCardH - 66) * k, handleFont, Ui.ACCENT, "LEFT")
End Sub

Private Sub DrawMessage(cvs As B4XCanvas, L As Float, T1 As Float, W As Float, k As Float, State As PostState, Ink As Int)
	Dim fnt As B4XFont = PxFont(MessageFont(State), mTextPx * k)
	Dim lh As Float = LineHeight(State)
	For i = 0 To mLines.Size - 1
		Dim line As String = mLines.Get(i)
		If line = "" Then Continue
		'baseline that centers the text in its line
		Dim y As Float = (T1 + i * lh + lh / 2 + mTextPx * 0.35) * k
		Select State.TextAlign
			Case 1
				cvs.DrawText(line, (L + W / 2) * k, y, fnt, Ink, "CENTER")
			Case 2
				cvs.DrawText(line, (L + W) * k, y, fnt, Ink, "RIGHT")
			Case Else
				cvs.DrawText(line, L * k, y, fnt, Ink, "LEFT")
		End Select
	Next
End Sub

Private Sub DrawAvatar(cvs As B4XCanvas, X As Float, Y As Float, D As Float, State As PostState)
	Dim rad As Float = D / 2
	If mHasAvatar Then
		Dim di As Int = Ceil(D)
		If mAvatarSizedD <> di Then
			mAvatarSized = mAvatar.Resize(di, di, False)
			mAvatarSizedD = di
		End If
		Dim dest As B4XRect
		dest.Initialize(X, Y, X + D, Y + D)
		Dim oval As B4XPath
		oval.InitializeOval(dest)
		cvs.ClipPath(oval)
		cvs.DrawBitmap(mAvatarSized, dest)
		cvs.RemoveClip
	Else
		cvs.DrawCircle(X + rad, Y + rad, rad, Ui.ACCENT, True, 0)
		Dim fp As FontPair = mFonts.Get(0)
		cvs.DrawText(Initials(State.DisplayName), X + rad, Y + rad + D * 0.14, PxFont(fp.Bold, D * 0.4), Ui.ON_ACCENT, "CENTER")
	End If
	'the ring also hides the rough edge left by the clip
	cvs.DrawCircle(X + rad, Y + rad, rad, 0xFFFFFFFF, False, Max(1, D * 0.035))
End Sub

Private Sub DrawBadge(cvs As B4XCanvas, CX As Float, CY As Float, R As Float)
	cvs.DrawCircle(CX, CY, R, Ui.ACCENT, True, 0)
	Dim tick As B4XPath
	tick.Initialize(CX - R * 0.45, CY + R * 0.02)
	tick.LineTo(CX - R * 0.1, CY + R * 0.38)
	tick.LineTo(CX + R * 0.48, CY - R * 0.32)
	cvs.DrawPath(tick, 0xFFFFFFFF, False, R * 0.24)
End Sub

Private Sub Initials(Name As String) As String
	Dim res As String = ""
	For Each part As String In Regex.Split(" +", Name.Trim)
		If part.Length > 0 And res.Length < 2 Then res = res & part.SubString2(0, 1).ToUpperCase
	Next
	If res = "" Then res = "Q"
	Return res
End Sub

Private Sub Ellipsize(cvs As B4XCanvas, Text As String, fnt As B4XFont, MaxW As Float) As String
	If Text = "" Then Return ""
	If cvs.MeasureText(Text, fnt).Width <= MaxW Then Return Text
	Dim n As Int = Text.Length - 1
	Do While n > 1 And cvs.MeasureText(Text.SubString2(0, n) & Chr(0x2026), fnt).Width > MaxW
		n = n - 1
	Loop
	Return Text.SubString2(0, n) & Chr(0x2026)
End Sub
#End Region

#Region Background
Private Sub BuildBackground(W As Int, H As Int, State As PostState, FullQuality As Boolean) As B4XBitmap
	Dim photoOn As Boolean = State.UsePhoto And mHasPhoto
	Dim key As String = W & "|" & H & "|" & photoOn & "|" & State.Brightness & "|" & FullQuality
	If photoOn Then
		key = key & "|" & mPhotoVersion & "|" & State.PhotoZoom & "|" & State.PhotoX & "|" & State.PhotoY & "|" & State.BlurLevel
	Else
		key = key & "|" & State.Gradient
	End If
	If key = mBackKey Then Return mBack

	Dim bmp As Bitmap
	bmp.InitializeMutable(W, H)
	Dim c As Canvas
	c.Initialize2(bmp)
	Dim full As Rect
	full.Initialize(0, 0, W, H)
	If photoOn Then
		Dim src As B4XBitmap = mPhotoSmall
		If FullQuality Then src = mPhoto
		Dim cropped As Bitmap = CropPhoto(src, W, H, State)
		c.DrawBitmap(cropped, Null, full)
	Else
		Dim gd As GradientDrawable
		gd.Initialize("TL_BR", Ui.GradientColors(State.Gradient))
		c.DrawDrawable(gd, full)
	End If
	If State.Brightness < 0 Then
		c.DrawRect(full, Ui.WithAlpha(0xFF000000, -State.Brightness * 2.1), True, 0)
	Else If State.Brightness > 0 Then
		c.DrawRect(full, Ui.WithAlpha(0xFFFFFFFF, State.Brightness * 2.1), True, 0)
	End If
	mBack = bmp
	mBackKey = key
	Return mBack
End Sub

Private Sub CropPhoto(Src As B4XBitmap, W As Int, H As Int, State As PostState) As B4XBitmap
	Dim fit As Float = Max(W / Src.Width, H / Src.Height) * State.PhotoZoom / 100
	Dim cw As Int = Max(1, Min(Src.Width, Floor(W / fit)))
	Dim ch As Int = Max(1, Min(Src.Height, Floor(H / fit)))
	Dim cx As Int = Floor((Src.Width - cw) * Clamp(State.PhotoX, 0, 1))
	Dim cy As Int = Floor((Src.Height - ch) * Clamp(State.PhotoY, 0, 1))
	Dim cut As B4XBitmap = Src.Crop(cx, cy, cw, ch)
	If State.BlurLevel > 0 Then Return Blur(cut, State.BlurLevel, W, H)
	Return cut.Resize(W, H, False)
End Sub

'Soft blur made only with bitmap scaling: halve down to a small image, then double back up.
Private Sub Blur(Src As B4XBitmap, Level As Int, W As Int, H As Int) As B4XBitmap
	Dim target As Int = Max(14, 260 - Level * 2.4)
	Dim cur As B4XBitmap = Src
	Do While cur.Width > target * 2
		cur = cur.Resize(Max(1, cur.Width / 2), Max(1, cur.Height / 2), False)
	Loop
	cur = cur.Resize(target, Max(1, target * H / W), False)
	Do While cur.Width * 2 < W
		cur = cur.Resize(cur.Width * 2, cur.Height * 2, False)
	Loop
	Return cur.Resize(W, H, False)
End Sub
#End Region

Private Sub Clamp(Value As Float, Lowest As Float, Highest As Float) As Float
	Return Max(Lowest, Min(Highest, Value))
End Sub
