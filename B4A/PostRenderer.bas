B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Draws the post. The preview and the exported image use the same code:
'the layout is always computed in export pixels and then scaled to the canvas.
Sub Class_Globals
	Private xui As XUI
	Private mDensity As Float
	Private mRuler As Canvas 'only measures texts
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
	'badge in the chosen colour
	Private mBadgeSheet As B4XBitmap
	Private mBadge As B4XBitmap
	Private mBadgeColor As Int
	'cached layout, in export pixels
	Private mLayoutKey As String
	Private mLines As List
	Private mTextPx As Float
	Private mCardW As Float
	Private mCardH As Float
	Private mNumberW As Float
	Private Const POST_ACCENT As Int = 0xFFFF7A45
	Private Const CODE_TOP As Int = 116 'height of the bar with the dots and the file name
	'card position from the last Draw, in canvas pixels
	Private mCardRect As B4XRect
	Type TextLine (Text As String, Marks As String, Number As Int)
	Type FontPair (Caption As String, Regular As Typeface, Bold As Typeface)
End Sub

Public Sub Initialize
	mDensity = TextScale
	Dim small As Bitmap
	small.InitializeMutable(4, 4)
	mRuler.Initialize2(small)
	mBadgeSheet = xui.LoadBitmap(File.DirAssets, "badges.png")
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

'Pixels in each unit of text size. Android includes here the letter size chosen by the user, which must not change the image.
Private Sub TextScale As Float
	Dim ctxt As JavaObject
	ctxt.InitializeContext
	Dim metrics As JavaObject = ctxt.RunMethodJO("getResources", Null).RunMethod("getDisplayMetrics", Null)
	Return metrics.GetField("scaledDensity")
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
	mPhotoSmall = Bmp.Resize(Min(1400, Bmp.Width), Min(1400, Bmp.Height), True)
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

'Scale of the final image: 2 gives 2160 pixels on the short side. Phones with very little memory get 1080.
Public Sub HdScale As Float
	Dim ctxt As JavaObject
	ctxt.InitializeContext
	Dim manager As JavaObject = ctxt.RunMethod("getSystemService", Array("activity"))
	Dim isLow As Boolean = manager.RunMethod("isLowRamDevice", Null)
	If isLow Then Return 1
	Return 2
End Sub

'The finished image. Scale 1 is the size in Ui.FormatSize.
Public Sub Export(State As PostState, Scale As Float) As B4XBitmap
	Dim size() As Int = Ui.FormatSize(State.FormatIndex)
	Dim pnl As B4XView = xui.CreatePanel("")
	Dim w As Int = size(0) * Scale
	Dim h As Int = size(1) * Scale
	pnl.SetLayoutAnimated(0, 0, 0, w, h)
	Dim cvs As B4XCanvas
	cvs.Initialize(pnl)
	Draw(cvs, w, h, State, Scale >= 1)
	cvs.Invalidate
	'the large background is not needed any more
	Dim none As B4XBitmap
	mBack = none
	mBackKey = ""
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

	UpdateLayout(refW, refH, State)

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
		Case 3
			DrawCode(cvs, cardLeft, cardTop, k, State, cardBase)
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
Private Sub UpdateLayout(RefW As Float, RefH As Float, State As PostState)
	Dim content As String
	Dim wanted As Int = State.TextSize
	If State.PostStyle = 3 Then
		content = State.CodeLanguage & "|" & State.LineNumbers & "|" & State.CodeText
		wanted = State.CodeSize
	Else
		content = State.FontIndex & "|" & State.HighlightKind & "|" & State.Message
	End If
	Dim key As String = State.PostStyle & "|" & wanted & "|" & State.FormatIndex & "|" & content
	If key = mLayoutKey Then Return
	mLayoutKey = key
	mCardW = Min(RefW * 0.88, 1240)
	Dim source As List
	If State.PostStyle = 3 Then source = CodeLines(State) Else source = MessageLines(State)
	mTextPx = wanted
	Do While True
		mLines.Initialize
		mNumberW = 0
		If State.PostStyle = 3 And State.LineNumbers Then mNumberW = RunWidth(source.Size, Typeface.MONOSPACE, mTextPx) + mTextPx
		Dim textW As Float = mCardW - 2 * PadX(State) - mNumberW
		For Each line As TextLine In source
			WrapLine(line, State, textW)
		Next
		mCardH = ExtraHeight(State) + mLines.Size * LineHeight(State)
		If mCardH <= RefH * 0.96 Or mTextPx <= 12 Then Exit
		mTextPx = Max(12, mTextPx * 0.93)
	Loop
End Sub

Private Sub NewLine(Text As String, Marks As String, Number As Int) As TextLine
	Dim res As TextLine
	res.Initialize
	res.Text = Text
	res.Marks = Marks
	res.Number = Number
	Return res
End Sub

Private Sub MessageLines(State As PostState) As List
	Dim parsed() As String = Markup.Parse(State.Message.Replace(TAB, " "))
	Return SplitLines(parsed(0), parsed(1))
End Sub

Private Sub SplitLines(Text As String, Marks As String) As List
	Dim res As List
	res.Initialize
	Dim start As Int = 0
	Do While True
		Dim last As Int = Text.IndexOf2(CRLF, start)
		If last < 0 Then last = Text.Length
		res.Add(NewLine(Text.SubString2(start, last), Marks.SubString2(start, last), res.Size + 1))
		If last >= Text.Length Then Exit
		start = last + 1
	Loop
	Return res
End Sub

Private Sub CodeLines(State As PostState) As List
	Dim res As List
	res.Initialize
	CodeColors.Start
	Dim code As String = State.CodeText.Replace(TAB, "    ").Replace(Chr(13), "")
	For Each line As TextLine In SplitLines(code, code)
		line.Marks = CodeColors.MarksOf(line.Text, State.CodeLanguage)
		res.Add(line)
	Next
	Return res
End Sub

Private Sub PadX(State As PostState) As Float
	If State.PostStyle = 0 Then Return 48
	If State.PostStyle = 1 Then Return 72
	If State.PostStyle = 3 Then Return 44
	Return 76
End Sub

'Card height without the message.
Private Sub ExtraHeight(State As PostState) As Float
	Select State.PostStyle
		Case 1
			Return 330
		Case 2
			Return 196
		Case 3
			Return CODE_TOP + 92
		Case Else
			Return 48 + 108 + 34 + 48
	End Select
End Sub

Private Sub LineHeight(State As PostState) As Float
	If State.PostStyle = 2 Then Return mTextPx * 1.2
	If State.PostStyle = 3 Then Return mTextPx * 1.5
	Return mTextPx * 1.38
End Sub

Private Sub FontOf(Mark As String, State As PostState) As Typeface
	If State.PostStyle = 3 Then Return Typeface.MONOSPACE
	Dim fp As FontPair = mFonts.Get(State.FontIndex)
	If State.PostStyle = 2 Or (Mark = "1" And State.HighlightKind = 3) Then Return fp.Bold
	Return fp.Regular
End Sub

'Px is in canvas pixels, B4XFont sizes are in text units.
Private Sub PxFont(tf As Typeface, Px As Float) As B4XFont
	Return xui.CreateFont(tf, Px / mDensity)
End Sub

Private Sub RunWidth(Text As String, tf As Typeface, Px As Float) As Float
	Return mRuler.MeasureStringWidth(Text, tf, Px / mDensity)
End Sub

'End of the run of equal marks that starts at Position.
Private Sub RunEnd(Marks As String, Position As Int) As Int
	Dim mark As String = Marks.SubString2(Position, Position + 1)
	Dim last As Int = Position + 1
	Do While last < Marks.Length
		If Marks.SubString2(last, last + 1) <> mark Then Exit
		last = last + 1
	Loop
	Return last
End Sub

'Width of a text whose parts can have different fonts.
Private Sub MarkedWidth(Text As String, Marks As String, Px As Float, State As PostState) As Float
	Dim total As Float = 0
	Dim p As Int = 0
	Do While p < Text.Length
		Dim last As Int = RunEnd(Marks, p)
		total = total + RunWidth(Text.SubString2(p, last), FontOf(Marks.SubString2(p, p + 1), State), Px)
		p = last
	Loop
	Return total
End Sub

Private Sub PartFits(line As TextLine, First As Int, Last As Int, State As PostState, MaxW As Float) As Boolean
	Return MarkedWidth(line.Text.SubString2(First, Last), line.Marks.SubString2(First, Last), mTextPx, State) <= MaxW
End Sub

'Adds to mLines the lines needed for one paragraph.
Private Sub WrapLine(line As TextLine, State As PostState, MaxW As Float)
	Dim isCode As Boolean = (State.PostStyle = 3)
	Dim n As Int = line.Text.Length
	Dim start As Int = 0
	Dim number As Int = line.Number
	If isCode = False Then
		Do While start < n
			If line.Text.SubString2(start, start + 1) <> " " Then Exit
			start = start + 1
		Loop
	End If
	If start >= n Then
		mLines.Add(NewLine("", "", number))
		Return
	End If
	Do While start < n
		Dim last As Int = start
		Do While last < n
			'the next word, with the spaces before it
			Dim nextEnd As Int = last
			Do While nextEnd < n
				If line.Text.SubString2(nextEnd, nextEnd + 1) <> " " Then Exit
				nextEnd = nextEnd + 1
			Loop
			Do While nextEnd < n
				If line.Text.SubString2(nextEnd, nextEnd + 1) = " " Then Exit
				nextEnd = nextEnd + 1
			Loop
			If PartFits(line, start, nextEnd, State, MaxW) = False Then Exit
			last = nextEnd
		Loop
		If last = start Then last = BreakWord(line, start, State, MaxW)
		mLines.Add(NewLine(line.Text.SubString2(start, last), line.Marks.SubString2(start, last), number))
		number = 0
		start = last
		Do While start < n
			If line.Text.SubString2(start, start + 1) <> " " Then Exit
			start = start + 1
		Loop
	Loop
End Sub

'Where to cut a word that is wider than a line.
Private Sub BreakWord(line As TextLine, Start As Int, State As PostState, MaxW As Float) As Int
	Dim last As Int = Start + 1
	Do While last < line.Text.Length
		If PartFits(line, Start, last + 1, State, MaxW) = False Then Exit
		last = last + 1
	Loop
	'do not cut an emoji in half
	Dim code As Int = Asc(line.Text.CharAt(last - 1))
	If code >= 0xD800 And code <= 0xDBFF Then
		If last > Start + 1 Then
			last = last - 1
		Else
			last = Min(line.Text.Length, last + 1)
		End If
	End If
	Return last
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
		DrawBadge(cvs, nameX * k + nameW + 30 * k, (T1 + pad + 32) * k, 17 * k, State)
	End If
	Dim handleFont As B4XFont = PxFont(fp.Regular, 32 * k)
	cvs.DrawText(Ellipsize(cvs, State.Handle, handleFont, (mCardW - pad * 2 - d - 26) * k), nameX * k, (T1 + pad + 92) * k, handleFont, Soft, "LEFT")
	DrawMessage(cvs, L + pad, T1 + pad + d + 34, mCardW - 2 * pad, k, State, Ink)
End Sub

Private Sub DrawQuote(cvs As B4XCanvas, L As Float, T1 As Float, k As Float, State As PostState, Ink As Int, Soft As Int)
	Dim fp As FontPair = mFonts.Get(0)
	Dim serif As FontPair = mFonts.Get(3)
	Dim cx As Float = L + mCardW / 2
	cvs.DrawText(Chr(0x201C), cx * k, (T1 + 196) * k, PxFont(serif.Bold, 210 * k), POST_ACCENT, "CENTER")
	DrawMessage(cvs, L + 72, T1 + 140, mCardW - 144, k, State, Ink)
	Dim y As Float = T1 + mCardH - 190 + 44
	cvs.DrawLine((cx - 36) * k, y * k, (cx + 36) * k, y * k, POST_ACCENT, Max(1, 5 * k))
	Dim nameFont As B4XFont = PxFont(fp.Bold, 36 * k)
	Dim shown As String = Ellipsize(cvs, State.DisplayName, nameFont, (mCardW - 200) * k)
	cvs.DrawText(shown, cx * k, (y + 58) * k, nameFont, Ink, "CENTER")
	If State.Verified And shown <> "" Then
		DrawBadge(cvs, cx * k + cvs.MeasureText(shown, nameFont).Width / 2 + 28 * k, (y + 45) * k, 15 * k, State)
	End If
	Dim handleFont As B4XFont = PxFont(fp.Regular, 28 * k)
	cvs.DrawText(Ellipsize(cvs, State.Handle, handleFont, (mCardW - 144) * k), cx * k, (y + 100) * k, handleFont, Soft, "CENTER")
End Sub

Private Sub DrawPoster(cvs As B4XCanvas, L As Float, T1 As Float, k As Float, State As PostState, Ink As Int)
	Dim fp As FontPair = mFonts.Get(0)
	Dim bar As B4XRect
	bar.Initialize((L + 40) * k, (T1 + 60) * k, (L + 50) * k, (T1 + mCardH - 60) * k)
	cvs.DrawRect(bar, POST_ACCENT, True, 0)
	DrawMessage(cvs, L + 76, T1 + 56, mCardW - 152, k, State, Ink)
	Dim handleFont As B4XFont = PxFont(fp.Bold, 32 * k)
	cvs.DrawText(Ellipsize(cvs, State.Handle, handleFont, (mCardW - 152) * k), (L + 76) * k, (T1 + mCardH - 66) * k, handleFont, POST_ACCENT, "LEFT")
End Sub

Private Sub DrawMessage(cvs As B4XCanvas, L As Float, T1 As Float, W As Float, k As Float, State As PostState, Ink As Int)
	Dim lh As Float = LineHeight(State)
	For i = 0 To mLines.Size - 1
		Dim line As TextLine = mLines.Get(i)
		If line.Text = "" Then Continue
		Dim x As Float = L * k
		If State.TextAlign > 0 Then
			Dim free As Float = W * k - MarkedWidth(line.Text, line.Marks, mTextPx * k, State)
			If State.TextAlign = 1 Then x = x + free / 2 Else x = x + free
		End If
		DrawMarked(cvs, line, x, (T1 + i * lh + lh / 2) * k, k, State, Ink)
	Next
End Sub

'Draws a line part by part. MiddleY is the middle of the line.
Private Sub DrawMarked(cvs As B4XCanvas, line As TextLine, X As Float, MiddleY As Float, k As Float, State As PostState, Ink As Int)
	Dim px As Float = mTextPx * k
	Dim y As Float = MiddleY + px * 0.35
	Dim palette() As Int = Ui.HighlightColors
	Dim shine As Int = palette(State.HighlightColor)
	Dim p As Int = 0
	Do While p < line.Text.Length
		Dim last As Int = RunEnd(line.Marks, p)
		Dim part As String = line.Text.SubString2(p, last)
		Dim mark As String = line.Marks.SubString2(p, p + 1)
		Dim tf As Typeface = FontOf(mark, State)
		Dim w As Float = RunWidth(part, tf, px)
		Dim color As Int = Ink
		If mark = "1" Then
			Dim area As B4XRect
			Select State.HighlightKind
				Case 1
					area.Initialize(X - px * 0.12, MiddleY - px * 0.6, X + w + px * 0.12, MiddleY + px * 0.62)
					Dim shape As B4XPath
					shape.InitializeRoundedRect(area, px * 0.16)
					cvs.DrawPath(shape, shine, True, 0)
					color = 0xFFFFFFFF
					If Ui.Luminance(shine) > 120 Then color = 0xFF14171C
				Case 2
					area.Initialize(X, y + px * 0.14, X + w, y + px * 0.23)
					cvs.DrawRect(area, shine, True, 0)
				Case Else
					color = shine
			End Select
		End If
		cvs.DrawText(part, X, y, PxFont(tf, px), color, "LEFT")
		X = X + w
		p = last
	Loop
End Sub

Private Sub DrawCode(cvs As B4XCanvas, L As Float, T1 As Float, k As Float, State As PostState, CardBase As Int)
	Dim fp As FontPair = mFonts.Get(0)
	'on a transparent card the letters are drawn over the background, as in the other styles
	Dim darkCard As Boolean = InkColor(State, CardBase) = 0xFFFFFFFF
	Dim soft As Int = CodeColors.ColorOf("4", darkCard)
	Dim dots() As Int = Array As Int(0xFFFF6B5E, 0xFFFFC04D, 0xFF4FCB6B)
	For i = 0 To 2
		cvs.DrawCircle((L + 54 + i * 36) * k, (T1 + 56) * k, 11 * k, dots(i), True, 0)
	Next
	Dim titleFont As B4XFont = PxFont(fp.Regular, 28 * k)
	cvs.DrawText(Ellipsize(cvs, State.CodeTitle, titleFont, (mCardW - 400) * k), (L + mCardW / 2) * k, (T1 + 66) * k, titleFont, soft, "CENTER")
	Dim px As Float = mTextPx * k
	Dim fnt As B4XFont = PxFont(Typeface.MONOSPACE, px)
	Dim lh As Float = LineHeight(State)
	For i = 0 To mLines.Size - 1
		Dim line As TextLine = mLines.Get(i)
		Dim y As Float = (T1 + CODE_TOP + i * lh + lh / 2) * k + px * 0.35
		Dim x As Float = (L + 44) * k
		If mNumberW > 0 And line.Number > 0 Then cvs.DrawText(line.Number, x + (mNumberW - mTextPx) * k, y, fnt, Ui.WithAlpha(soft, 150), "RIGHT")
		x = x + mNumberW * k
		Dim p As Int = 0
		Do While p < line.Text.Length
			Dim last As Int = RunEnd(line.Marks, p)
			Dim part As String = line.Text.SubString2(p, last)
			cvs.DrawText(part, x, y, fnt, CodeColors.ColorOf(line.Marks.SubString2(p, p + 1), darkCard), "LEFT")
			x = x + RunWidth(part, Typeface.MONOSPACE, px)
			p = last
		Loop
	Next
	Dim handleFont As B4XFont = PxFont(fp.Regular, 26 * k)
	cvs.DrawText(Ellipsize(cvs, State.Handle, handleFont, (mCardW - 88) * k), (L + mCardW - 44) * k, (T1 + mCardH - 34) * k, handleFont, soft, "RIGHT")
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
		cvs.DrawCircle(X + rad, Y + rad, rad, POST_ACCENT, True, 0)
		Dim fp As FontPair = mFonts.Get(0)
		cvs.DrawText(Initials(State.DisplayName), X + rad, Y + rad + D * 0.14, PxFont(fp.Bold, D * 0.4), 0xFF20110A, "CENTER")
	End If
	'the ring also hides the rough edge left by the clip
	cvs.DrawCircle(X + rad, Y + rad, rad, 0xFFFFFFFF, False, Max(1, D * 0.035))
End Sub

'The badge is an image (badges.png), with one picture for each colour of Ui.BadgeColors
Private Sub DrawBadge(cvs As B4XCanvas, CX As Float, CY As Float, R As Float, State As PostState)
	If mBadge.IsInitialized = False Or mBadgeColor <> State.BadgeColor Then
		mBadge = mBadgeSheet.Crop(State.BadgeColor * 128, 0, 128, 128)
		mBadgeColor = State.BadgeColor
	End If
	Dim half As Float = R * 1.27
	Dim dest As B4XRect
	dest.Initialize(CX - half, CY - half, CX + half, CY + half)
	cvs.DrawBitmap(mBadge, dest)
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
