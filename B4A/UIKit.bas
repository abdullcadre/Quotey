B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Visual parts of Quotey: texts, icons, buttons, cards, dialogs and messages, always with the same look and the same motion.
'When a part is clicked, the sub "Action" of the object "Target" is called with "Value".
'The names of the actions need an underscore, so that the obfuscator keeps them.
Sub Class_Globals
	Private xui As XUI
	Private Sheet As B4XBitmap
	Private Cache As Map
	Private mRoot As B4XView
	Private DialogShade As B4XView
	Private DialogBox As B4XView
	Private DialogOpen As Boolean
	Private ToastBox As B4XView
	Private ToastNumber As Int
	Private MotionOn As Boolean
	Public Const TITLE_HEIGHT As Int = 56dip
	Public Const ENTER_MS As Int = 220
	Public Const EXIT_MS As Int = 160
End Sub

Public Sub Initialize
	Sheet = xui.LoadBitmap(File.DirAssets, "icons.png")
	Cache.Initialize
End Sub

'The page being shown. Dialogs and messages open over everything inside it.
Public Sub SetRoot (RootView As B4XView)
	mRoot = RootView
	mRoot.Color = Theme.Background
	DialogOpen = False
	ToastNumber = ToastNumber + 1
	Dim jo As JavaObject
	jo.InitializeStatic("android.animation.ValueAnimator")
	MotionOn = jo.RunMethod("areAnimatorsEnabled", Null)
End Sub

'Colour behind the system bars, and dark or light icons on them.
Public Sub PaintBars
	Dim jo As JavaObject = Me
	jo.RunMethod("setBars", Array(Theme.SideBack, Theme.Dark))
End Sub

#Region Motion
'Duration of an animation; zero when the user turned animations off in Android.
Public Sub Ms (Duration As Int) As Int
	If MotionOn Then Return Duration
	Return 0
End Sub

Public Sub FadeIn (Part As B4XView, Duration As Int)
	If MotionOn = False Then Return
	Part.Alpha = 0
	Part.SetAlphaAnimated(Duration, 1)
End Sub

'The content of a page slides in from the right, a short distance.
Public Sub EnterPage (Body As B4XView)
	If MotionOn = False Then Return
	Dim place As Int = Body.Left
	Body.SetLayoutAnimated(0, place + 28dip, Body.Top, Body.Width, Body.Height)
	Body.SetLayoutAnimated(ENTER_MS, place, Body.Top, Body.Width, Body.Height)
	FadeIn(Body, ENTER_MS)
End Sub

'Light vibration, as when the card reaches the centre.
Public Sub Tick (Part As B4XView)
	Dim jo As JavaObject = Part
	jo.RunMethod("performHapticFeedback", Array(4))
End Sub
#End Region

#Region Texts and images
'AlignV: TOP, CENTER or BOTTOM. AlignH: LEFT, CENTER or RIGHT.
Public Sub CreateLabel (Text As String, Size As Float, Color As Int, Bold As Boolean, AlignV As String, AlignH As String) As B4XView
	Dim l As Label
	l.Initialize("")
	Dim x As B4XView = l
	x.Text = Text
	x.TextColor = Color
	If Bold Then
		x.Font = xui.CreateDefaultBoldFont(Size)
	Else
		x.Font = xui.CreateDefaultFont(Size)
	End If
	x.SetTextAlignment(AlignV, AlignH)
	'With the large letters of Android, the text gets smaller instead of being cut. The last number is the unit, sp
	Dim biggest As Int = Size
	Dim native As JavaObject = x
	If biggest > 9 Then native.RunMethod("setAutoSizeTextTypeUniformWithConfiguration", Array(9, biggest, 1, 2))
	Return x
End Sub

Public Sub IconBitmap (Column As Int, Row As Int, Side As Int) As B4XBitmap
	Dim key As String = Column & "_" & Row & "_" & Side
	If Cache.ContainsKey(key) = False Then
		Dim cell As B4XBitmap = Sheet.Crop(Column * 96, Row * 96, 96, 96)
		Cache.Put(key, cell.Resize(Side, Side, True))
	End If
	Return Cache.Get(key)
End Sub

Public Sub CreateIcon (Column As Int, Row As Int, Side As Int) As B4XView
	Return ShowBitmap(IconBitmap(Column, Row, Side))
End Sub

Public Sub ShowBitmap (Picture As B4XBitmap) As B4XView
	Dim iv As ImageView
	iv.Initialize("")
	Dim x As B4XView = iv
	x.SetBitmap(Picture)
	'Android would show it in its own size and cut the rest
	iv.Gravity = Gravity.FILL
	Return x
End Sub

Public Sub CreateImage (FileName As String, Side As Int) As B4XView
	Return ShowBitmap(xui.LoadBitmapResize(File.DirAssets, FileName, Side, Side, True))
End Sub

'Name read by TalkBack for parts that only have an icon.
Public Sub Describe (Part As B4XView, Text As String) As B4XView
	Dim jo As JavaObject = Part
	jo.RunMethod("setContentDescription", Array(Text))
	Return Part
End Sub
#End Region

#Region Cards and buttons
Public Sub CreatePanel (Color As Int) As B4XView
	Dim p As B4XView = xui.CreatePanel("")
	p.Color = Color
	Return p
End Sub

Public Sub CreateCard (Color As Int, BorderColor As Int, Radius As Int) As B4XView
	Dim p As B4XView = xui.CreatePanel("")
	p.SetColorAndBorder(Color, 1dip, BorderColor, Radius)
	Return p
End Sub

Public Sub CreateClickable (Target As Object, Action As String, Value As Object, Color As Int, PressColor As Int, BorderColor As Int, Radius As Int) As B4XView
	Dim p As B4XView = xui.CreatePanel("Part")
	Dim m As Map
	m.Initialize
	m.Put("target", Target)
	m.Put("action", Action)
	m.Put("value", Value)
	m.Put("radius", Radius)
	p.Tag = m
	SetColors(p, Color, PressColor, BorderColor)
	Return p
End Sub

'Changes the colours of a part made with CreateClickable. The part answers to the finger with PressColor.
Public Sub SetColors (Part As B4XView, Color As Int, PressColor As Int, BorderColor As Int)
	Dim m As Map = Part.Tag
	Dim radius As Int = m.Get("radius")
	Dim size As Int = 1dip
	If BorderColor = Theme.CLEAR Then size = 0
	Dim normal As ColorDrawable
	normal.Initialize2(Color, radius, size, BorderColor)
	Dim pressed As ColorDrawable
	pressed.Initialize2(PressColor, radius, size, BorderColor)
	Dim states As StateListDrawable
	states.Initialize
	states.AddState(states.State_Pressed, pressed)
	states.AddCatchAllState(normal)
	Dim native As Panel = Part
	native.Background = states
End Sub

'Style: primary, soft or outline. Icon -1 means no icon.
Public Sub CreateButton (Target As Object, Action As String, Value As Object, Text As String, Icon As Int, Style As String, Width As Int, Height As Int) As B4XView
	Dim back As Int = Theme.AccentSoft
	Dim press As Int = Theme.AccentSoftHover
	Dim border As Int = Theme.CLEAR
	Dim color As Int = Theme.Accent
	Dim row As Int = Theme.RowAccent
	Select Style
		Case "primary"
			back = Theme.PRIMARY
			press = Theme.PRIMARY_HOVER
			color = Theme.WHITE
			row = Theme.ROW_WHITE
		Case "outline"
			back = Theme.Surface
			press = Theme.SurfaceHover
			border = Theme.Line
			color = Theme.TextMain
			row = Theme.RowText
	End Select
	Dim p As B4XView = CreateClickable(Target, Action, Value, back, press, border, 8dip)
	If Icon >= 0 Then
		p.AddView(CreateIcon(Icon, row, 18dip), 14dip, (Height - 18dip) / 2, 18dip, 18dip)
		p.AddView(CreateLabel(Text, 14, color, True, "CENTER", "LEFT"), 40dip, 0, Width - 46dip, Height)
	Else
		p.AddView(CreateLabel(Text, 14, color, True, "CENTER", "CENTER"), 6dip, 0, Width - 12dip, Height)
	End If
	Return p
End Sub

Public Sub CreateIconButton (Target As Object, Action As String, Value As Object, Column As Int, Row As Int, Text As String, Side As Int) As B4XView
	Dim p As B4XView = CreateClickable(Target, Action, Value, Theme.CLEAR, Theme.SurfaceHover, Theme.CLEAR, 8dip)
	p.AddView(CreateIcon(Column, Row, 22dip), (Side - 22dip) / 2, (Side - 22dip) / 2, 22dip, 22dip)
	Return Describe(p, Text)
End Sub

'Two or more options side by side in the same box. Items is a list of Array As String(value, text, icon).
Public Sub AddSegments (Parent As B4XView, Target As Object, Action As String, Items As List, Selected As String, Left As Int, Top As Int, Width As Int, Height As Int)
	Dim box As B4XView = CreateCard(Theme.SurfaceSoft, Theme.Line, 10dip)
	Parent.AddView(box, Left, Top, Width, Height)
	Dim itemWidth As Int = (Width - 8dip) / Items.Size
	For i = 0 To Items.Size - 1
		Dim item() As String = Items.Get(i)
		Dim active As Boolean = (item(0) = Selected)
		Dim back As Int = Theme.SurfaceSoft
		Dim color As Int = Theme.TextMuted
		Dim row As Int = Theme.ROW_GREY
		If active Then
			back = Theme.AccentSoft
			color = Theme.Accent
			row = Theme.RowAccent
		End If
		Dim p As B4XView = CreateClickable(Target, Action, item(0), back, Theme.SurfaceHover, Theme.CLEAR, 7dip)
		Dim icon As Int = item(2)
		If icon >= 0 Then
			p.AddView(CreateIcon(icon, row, 18dip), 14dip, (Height - 26dip) / 2, 18dip, 18dip)
			p.AddView(CreateLabel(item(1), 13, color, True, "CENTER", "LEFT"), 40dip, 0, itemWidth - 44dip, Height - 8dip)
		Else
			p.AddView(CreateLabel(item(1), 13, color, True, "CENTER", "CENTER"), 4dip, 0, itemWidth - 8dip, Height - 8dip)
		End If
		box.AddView(p, 4dip + i * itemWidth, 4dip, itemWidth, Height - 8dip)
	Next
End Sub

'Title bar with the back button. Returns the area below it, already in motion.
Public Sub CreatePage (Target As Object, Title As String) As B4XView
	mRoot.RemoveAllViews
	Dim bar As B4XView = CreatePanel(Theme.SideBack)
	mRoot.AddView(bar, 0, 0, mRoot.Width, TITLE_HEIGHT)
	bar.AddView(CreatePanel(Theme.Line), 0, TITLE_HEIGHT - 1dip, mRoot.Width, 1dip)
	bar.AddView(CreateIconButton(Target, "Go_Back", "", Theme.IC_BACK, Theme.RowText, Lang.T("Back"), 48dip), 4dip, 4dip, 48dip, 48dip)
	bar.AddView(CreateLabel(Title, 17, Theme.TextMain, True, "CENTER", "LEFT"), 60dip, 0, mRoot.Width - 190dip, TITLE_HEIGHT - 1dip)
	Dim body As B4XView = CreatePanel(Theme.CLEAR)
	mRoot.AddView(body, 0, TITLE_HEIGHT, mRoot.Width, mRoot.Height - TITLE_HEIGHT)
	EnterPage(body)
	Return body
End Sub

'Area with vertical scrolling that fills Parent. Returns the panel that receives the content.
Public Sub AddScroll (Parent As B4XView, ContentHeight As Int) As B4XView
	Dim sv As ScrollView
	sv.Initialize(ContentHeight)
	Parent.AddView(sv, 0, 0, Parent.Width, Parent.Height)
	Dim x As B4XView = sv.Panel
	x.Color = Theme.CLEAR
	Return x
End Sub

Public Sub OpenLink (Url As String)
	Try
		Dim i As Intent
		i.Initialize(i.ACTION_VIEW, Url)
		StartActivity(i)
	Catch
		Log(LastException)
		ShowToast(Lang.T("There is no app to open this."))
	End Try
End Sub

Private Sub Part_Click
	Dim p As B4XView = Sender
	Dim m As Map = p.Tag
	CallSub2(m.Get("target"), m.Get("action"), m.Get("value"))
End Sub
#End Region

#Region Dialogs and messages
Private Sub OpenDialog (Width As Int, Height As Int) As B4XView
	CloseDialog
	DialogShade = CreateClickable(Me, "Ignore_Click", "", Theme.SHADE, Theme.SHADE, Theme.CLEAR, 0)
	mRoot.AddView(DialogShade, 0, 0, mRoot.Width, mRoot.Height)
	FadeIn(DialogShade, EXIT_MS)
	DialogBox = CreateCard(Theme.Surface, Theme.Line, 16dip)
	Dim left As Int = (mRoot.Width - Width) / 2
	Dim top As Int = (mRoot.Height - Height) / 2
	mRoot.AddView(DialogBox, left, top + 16dip, Width, Height)
	DialogBox.SetLayoutAnimated(Ms(ENTER_MS), left, top, Width, Height)
	FadeIn(DialogBox, ENTER_MS)
	DialogOpen = True
	Return DialogBox
End Sub

'True if there was a dialog to close.
Public Sub CloseDialog As Boolean
	If DialogOpen = False Then Return False
	DialogOpen = False
	DialogBox.RemoveViewFromParent
	DialogShade.RemoveViewFromParent
	Return True
End Sub

Private Sub Ignore_Click (Value As Object)
End Sub

'Question with two answers and, when OptionText is not empty, a tick box.
'Calls Action of Target with a map: yes, ticked, value.
Public Sub Ask (Icon As Int, Title As String, Text As String, YesText As String, NoText As String, OptionText As String, Target As Object, Action As String, Value As Object)
	Dim w As Int = Min(440dip, mRoot.Width - 32dip)
	Dim extra As Int = 0
	If OptionText <> "" Then extra = 48dip
	Dim box As B4XView = OpenDialog(w, 206dip + extra)
	box.AddView(CreateIcon(Icon, Theme.RowAccent, 26dip), 24dip, 24dip, 26dip, 26dip)
	box.AddView(CreateLabel(Title, 17, Theme.TextMain, True, "CENTER", "LEFT"), 62dip, 14dip, w - 84dip, 46dip)
	box.AddView(CreateLabel(Text, 14, Theme.TextMuted, False, "TOP", "LEFT"), 24dip, 66dip, w - 48dip, 62dip)
	Dim choice As Map
	choice.Initialize
	choice.Put("target", Target)
	choice.Put("action", Action)
	choice.Put("value", Value)
	choice.Put("ticked", False)
	If OptionText <> "" Then
		Dim option As B4XView = CreateClickable(Me, "Toggle_Option", choice, Theme.Surface, Theme.SurfaceSoft, Theme.CLEAR, 8dip)
		box.AddView(option, 16dip, 130dip, w - 32dip, 48dip)
		Dim mark As B4XView = CreateIcon(Theme.IC_CHECKED, Theme.RowAccent, 22dip)
		option.AddView(mark, 8dip, 13dip, 22dip, 22dip)
		mark.Visible = False
		Dim empty As B4XView = CreateIcon(Theme.IC_SQUARE, Theme.ROW_GREY, 22dip)
		option.AddView(empty, 8dip, 13dip, 22dip, 22dip)
		option.AddView(CreateLabel(OptionText, 14, Theme.TextMain, False, "CENTER", "LEFT"), 40dip, 0, w - 80dip, 48dip)
		choice.Put("ticked_icon", mark)
		choice.Put("empty_icon", empty)
	End If
	Dim half As Int = (w - 58dip) / 2
	box.AddView(CreateButton(Me, "Answer_No", choice, NoText, -1, "outline", half, 44dip), 24dip, 142dip + extra, half, 44dip)
	box.AddView(CreateButton(Me, "Answer_Yes", choice, YesText, -1, "primary", half, 44dip), 34dip + half, 142dip + extra, half, 44dip)
End Sub

Private Sub Toggle_Option (Choice As Object)
	Dim m As Map = Choice
	Dim on As Boolean = Not(m.Get("ticked"))
	m.Put("ticked", on)
	Dim ticked As B4XView = m.Get("ticked_icon")
	Dim empty As B4XView = m.Get("empty_icon")
	ticked.Visible = on
	empty.Visible = Not(on)
End Sub

Private Sub Answer_Yes (Choice As Object)
	SendAnswer(Choice, True)
End Sub

Private Sub Answer_No (Choice As Object)
	SendAnswer(Choice, False)
End Sub

'Choice stays As Object: CallSub2 does not unwrap a variable declared As Map, and the other side could not read it.
Private Sub SendAnswer (Choice As Object, Yes As Boolean)
	CloseDialog
	Dim m As Map = Choice
	m.Put("yes", Yes)
	CallSub2(m.Get("target"), m.Get("action"), Choice)
End Sub

'Short message at the bottom, which goes away by itself.
Public Sub ShowToast (Text As String)
	If ToastBox.IsInitialized Then
		If ToastBox.Parent.IsInitialized Then ToastBox.RemoveViewFromParent
	End If
	Dim w As Int = Min(520dip, mRoot.Width - 40dip)
	Dim h As Int = 50dip
	If Text.Length > 44 Then h = 66dip
	ToastBox = CreateCard(Theme.TOAST, Theme.TOAST, 12dip)
	ToastBox.AddView(CreateLabel(Text, 14, Theme.WHITE, False, "CENTER", "LEFT"), 18dip, 4dip, w - 36dip, h - 8dip)
	Dim left As Int = (mRoot.Width - w) / 2
	Dim top As Int = mRoot.Height - h - 84dip
	mRoot.AddView(ToastBox, left, top + 16dip, w, h)
	ToastBox.SetLayoutAnimated(Ms(ENTER_MS), left, top, w, h)
	FadeIn(ToastBox, ENTER_MS)
	ToastNumber = ToastNumber + 1
	Dim mine As Int = ToastNumber
	Dim duration As Int = 3000
	If Text.Length > 44 Then duration = 6000
	Sleep(duration)
	If mine <> ToastNumber Then Return
	ToastBox.SetVisibleAnimated(Ms(EXIT_MS), False)
End Sub
#End Region

#If JAVA
public void setBars(int color, boolean dark) {
	android.view.Window w = getActivityBA().activity.getWindow();
	w.getDecorView().setBackgroundColor(color);
	int light = android.view.View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR | android.view.View.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR;
	int now = w.getDecorView().getSystemUiVisibility();
	w.getDecorView().setSystemUiVisibility(dark ? now & ~light : now | light);
}
#End If
