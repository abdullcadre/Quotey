B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Editor: title bar with the side menu, live preview, tools of the selected tab and the tabs.
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Public Kit As UIKit
	Public State As PostState
	Public Renderer As PostRenderer
	Public Media As MediaStoreHelper
	Public Posts As PostStore
	Private PageText As TextPage
	Private PageAvatar As AvatarPage
	Private PagePosts As PostsPage
	Private PageSettings As SettingsPage
	Private PageAbout As AboutPage

	Private Const TITLE_H As Int = 56dip
	Private Const TOOLS_H As Int = 208dip
	Private Const TABS_H As Int = 60dip
	Private Const SIDE_WIDTH As Int = 280dip
	Private Const TAB_TEXT As Int = 0
	Private Const TAB_STYLE As Int = 1
	Private Const TAB_HIGHLIGHT As Int = 2
	Private Const TAB_CARD As Int = 3
	Private Const TAB_BACK As Int = 4
	Private Const TAB_FORMAT As Int = 5
	Private Const TAB_COUNT As Int = 6

	Private Stage As B4XView
	Private Preview As B4XView
	Private PreviewCanvas As B4XCanvas
	Private PreviewReady As Boolean
	Private ToolScroll As ScrollView
	Private Tools As B4XView
	Private TabBar As B4XView
	Private TabMark As B4XView
	Private TabNormal As List
	Private TabActive As List
	Private TabCaptions As List
	Private CurrentTab As Int = TAB_STYLE
	Private btnUndo, btnRedo As B4XView
	Private Shade, Side As B4XView
	Private SideOpen As Boolean

	Private Chips As List
	Type ChipInfo (Ring As B4XView, Face As B4XView, GroupName As String, Index As Int, IsSwatch As Boolean)
	Private SliderValues As Map

	Private UndoSteps As List
	Private RedoSteps As List
	Private LastKey As String
	Private LastTime As Long
	Private Changed As Boolean 'there is work that is not in My posts

	Private TouchX, TouchY As Float
	Private StartA, StartB As Float
	Private Dragging As Boolean
	Private ShowGuides As Boolean
	Private CenteredX, CenteredY As Boolean
	Private Busy As Boolean
	Private Ready As Boolean
	Private Showing As Boolean 'this page is the one on the screen
	Private Chooser As ContentChooser
End Sub

Public Sub Initialize
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Prefs.Load
	Kit.Initialize
	State.Initialize
	Renderer.Initialize
	Media.Initialize
	Posts.Initialize
	UndoSteps.Initialize
	RedoSteps.Initialize
	LoadBackPhoto
	If File.Exists(File.DirInternal, "avatar.jpg") Then
		Renderer.UseAvatar(xui.LoadBitmap(File.DirInternal, "avatar.jpg"))
	End If
	PageText.Initialize
	PageAvatar.Initialize
	PagePosts.Initialize
	PageSettings.Initialize
	PageAbout.Initialize
	B4XPages.AddPage("text", PageText)
	B4XPages.AddPage("avatar", PageAvatar)
	B4XPages.AddPage("posts", PagePosts)
	B4XPages.AddPage("settings", PageSettings)
	B4XPages.AddPage("about", PageAbout)
	Ready = True
End Sub

'Rebuilt each time, because the theme, the language or the post may have changed in another page.
Private Sub B4XPage_Appear
	If Ready = False Then Return
	Showing = True
	BuildPage
	ReadSharedText
End Sub

Private Sub B4XPage_Resize (Width As Int, Height As Int)
	If Ready And Showing Then BuildPage
End Sub

Private Sub B4XPage_Disappear
	Showing = False
	If Ready Then State.Save
End Sub

'Android calls this for every page, even those never opened, so only this one saves.
Private Sub B4XPage_Background
	If Ready Then State.Save
End Sub

Private Sub B4XPage_Foreground
	If Ready = False Then Return
	If Showing Then
		ReadSharedText
	Else If HasSharedText Then
		'another page is open: come back here first, and the text is read when this one appears
		B4XPages.ShowPageAndRemovePreviousPages(B4XPages.GetPageId(Me))
	End If
End Sub

'The back key closes what is open before leaving the app.
Private Sub B4XPage_CloseRequest As ResumableSub
	If Kit.CloseDialog Then Return False
	If SideOpen Then
		Close_Side("")
		Return False
	End If
	Return True
End Sub

Private Sub HasSharedText As Boolean
	Dim act As Activity = B4XPages.GetNativeParent(Me)
	Dim in1 As Intent = act.GetStartingIntent
	If in1.IsInitialized = False Then Return False
	If in1.Action <> in1.ACTION_SEND Or in1.HasExtra("quotey_read") Then Return False
	Return in1.HasExtra("android.intent.extra.TEXT")
End Sub

'Text that another app sent with its share button.
Private Sub ReadSharedText
	If HasSharedText = False Then Return
	Dim act As Activity = B4XPages.GetNativeParent(Me)
	Dim in1 As Intent = act.GetStartingIntent
	in1.PutExtra("quotey_read", True)
	Dim received As String = in1.GetExtra("android.intent.extra.TEXT")
	received = received.Trim
	If received = "" Then Return
	KeepCurrent
	Remember("shared")
	State.StartNew
	If State.PostStyle = State.STYLE_CODE Then State.PostStyle = State.STYLE_POST
	State.Message = received.SubString2(0, Min(received.Length, 600))
	BuildPage
	Kit.ShowToast(Lang.T("Text received. Now give it a look."))
End Sub

Private Sub LoadBackPhoto
	If File.Exists(File.DirInternal, "background.jpg") Then
		Renderer.UseBackPhoto(xui.LoadBitmap(File.DirInternal, "background.jpg"))
	Else
		State.UsePhoto = False
	End If
End Sub

#Region Page structure
Private Sub BuildPage
	If Root.Width = 0 Or Root.Height = 0 Then Return
	Root.RemoveAllViews
	SideOpen = False
	Kit.SetRoot(Root)
	Kit.PaintBars
	Dim act As Activity = B4XPages.GetNativeParent(Me)
	act.Color = Theme.SideBack
	Dim w As Int = Root.Width
	Dim h As Int = Root.Height

	Stage = Kit.CreatePanel(Theme.Background)
	Root.AddView(Stage, 0, TITLE_H, w, h - TITLE_H - TOOLS_H - TABS_H)

	Dim bar As B4XView = Kit.CreatePanel(Theme.SideBack)
	Root.AddView(bar, 0, 0, w, TITLE_H)
	bar.AddView(Kit.CreatePanel(Theme.Line), 0, TITLE_H - 1dip, w, 1dip)
	bar.AddView(Kit.CreateIconButton(Me, "Open_Side", "", Theme.IC_MENU, Theme.RowText, Lang.T("Menu"), 48dip), 4dip, 4dip, 48dip, 48dip)
	bar.AddView(Kit.CreateImage("quotey.png", 26dip), 58dip, 15dip, 26dip, 26dip)
	bar.AddView(Kit.CreateLabel("Quotey", 16, Theme.TextMain, True, "CENTER", "LEFT"), 92dip, 0, Max(10dip, w - 292dip), TITLE_H - 1dip)
	btnUndo = Kit.CreateIconButton(Me, "Undo_Change", "", Theme.IC_UNDO, Theme.RowText, Lang.T("Undo"), 44dip)
	bar.AddView(btnUndo, w - 196dip, 6dip, 44dip, 44dip)
	btnRedo = Kit.CreateIconButton(Me, "Redo_Change", "", Theme.IC_REDO, Theme.RowText, Lang.T("Redo"), 44dip)
	bar.AddView(btnRedo, w - 152dip, 6dip, 44dip, 44dip)
	bar.AddView(Kit.CreateIconButton(Me, "Share_Image", "", Theme.IC_SHARE, Theme.RowText, Lang.T("Share"), 44dip), w - 108dip, 6dip, 44dip, 44dip)
	Dim btnSave As B4XView = Kit.CreateClickable(Me, "Save_Image", "", Theme.PRIMARY, Theme.PRIMARY_HOVER, Theme.CLEAR, 8dip)
	btnSave.AddView(Kit.CreateIcon(Theme.IC_SAVE, Theme.ROW_WHITE, 22dip), 13dip, 10dip, 22dip, 22dip)
	bar.AddView(Kit.Describe(btnSave, Lang.T("Save image")), w - 58dip, 7dip, 48dip, 42dip)
	ShowUndo

	ToolScroll.Initialize(TOOLS_H)
	Root.AddView(ToolScroll, 0, h - TOOLS_H - TABS_H, w, TOOLS_H)
	ToolScroll.Color = Theme.SideBack
	Tools = ToolScroll.Panel
	Tools.Color = Theme.SideBack
	TabBar = Kit.CreatePanel(Theme.SideBack)
	Root.AddView(TabBar, 0, h - TABS_H, w, TABS_H)

	BuildTabs
	BuildTools
	BuildPreview
	BuildSide
End Sub

Private Sub BuildTabs
	TabNormal.Initialize
	TabActive.Initialize
	TabCaptions.Initialize
	TabBar.AddView(Kit.CreatePanel(Theme.Line), 0, 0, TabBar.Width, 1dip)
	Dim icons() As Int = Array As Int(Theme.IC_TEXT, Theme.IC_STYLE, Theme.IC_HIGHLIGHT, Theme.IC_CARD, Theme.IC_IMAGE, Theme.IC_FORMAT)
	Dim names() As String = Array As String("Text", "Style", "Highlight", "Card", "Background", "Format")
	Dim tw As Int = TabBar.Width / TAB_COUNT
	For i = 0 To TAB_COUNT - 1
		Dim hit As B4XView = Kit.CreateClickable(Me, "Choose_Tab", i, Theme.CLEAR, Theme.SurfaceHover, Theme.CLEAR, 8dip)
		TabBar.AddView(Kit.Describe(hit, Lang.T(names(i))), i * tw, 4dip, tw, TABS_H - 6dip)
		Dim normal As B4XView = Kit.CreateIcon(icons(i), Theme.ROW_GREY, 22dip)
		Dim active As B4XView = Kit.CreateIcon(icons(i), Theme.RowAccent, 22dip)
		hit.AddView(normal, (tw - 22dip) / 2, 7dip, 22dip, 22dip)
		hit.AddView(active, (tw - 22dip) / 2, 7dip, 22dip, 22dip)
		Dim cap As B4XView = Kit.CreateLabel(Lang.T(names(i)), 11, Theme.TextMuted, False, "CENTER", "CENTER")
		hit.AddView(cap, 1dip, 31dip, tw - 2dip, 18dip)
		TabNormal.Add(normal)
		TabActive.Add(active)
		TabCaptions.Add(cap)
	Next
	TabMark = Kit.CreateCard(Theme.PRIMARY, Theme.PRIMARY, 2dip)
	TabBar.AddView(TabMark, CurrentTab * tw + (tw - 28dip) / 2, 0, 28dip, 3dip)
	StyleTabs
End Sub

Private Sub StyleTabs
	For i = 0 To TAB_COUNT - 1
		Dim selected As Boolean = (i = CurrentTab)
		Dim normal As B4XView = TabNormal.Get(i)
		Dim active As B4XView = TabActive.Get(i)
		Dim cap As B4XView = TabCaptions.Get(i)
		normal.Visible = Not(selected)
		active.Visible = selected
		cap.TextColor = Theme.TextMuted
		If selected Then cap.TextColor = Theme.Accent
	Next
End Sub

Private Sub Choose_Tab (Value As Object)
	Dim index As Int = Value
	If index = TAB_TEXT Then
		Edit_Text("")
		Return
	End If
	If index = CurrentTab Then
		ToolScroll.ScrollPosition = 0
		Return
	End If
	CurrentTab = index
	StyleTabs
	Dim tw As Int = TabBar.Width / TAB_COUNT
	TabMark.Left = index * tw + (tw - 28dip) / 2
	BuildTools
	ToolScroll.ScrollPosition = 0
	If ShowGuides Then DrawPreview
End Sub

Private Sub Edit_Text (Value As Object)
	B4XPages.ShowPage("text")
End Sub
#End Region

#Region Side menu
Private Sub BuildSide
	Shade = Kit.CreateClickable(Me, "Close_Side", "", Theme.SHADE, Theme.SHADE, Theme.CLEAR, 0)
	Root.AddView(Shade, 0, 0, Root.Width, Root.Height)
	Shade.Visible = False
	Side = Kit.CreateClickable(Me, "Ignore_Side", "", Theme.SideBack, Theme.SideBack, Theme.CLEAR, 0)
	Root.AddView(Side, 0, 0, SIDE_WIDTH, Root.Height)
	Side.Visible = False
	Side.AddView(Kit.CreateImage("quotey.png", 36dip), 20dip, 20dip, 36dip, 36dip)
	Side.AddView(Kit.CreateLabel("Quotey", 19, Theme.TextMain, True, "CENTER", "LEFT"), 68dip, 14dip, SIDE_WIDTH - 84dip, 48dip)
	Dim bw As Int = SIDE_WIDTH - 24dip
	Side.AddView(Kit.CreateButton(Me, "New_Post", "", Lang.T("New post"), Theme.IC_PLUS, "primary", bw, 46dip), 12dip, 76dip, bw, 46dip)
	AddSection(0, "editor", Lang.T("Editor"), Theme.IC_EDIT, "")
	Dim count As Int = Posts.Ids.Size
	Dim total As String = ""
	If count > 0 Then total = count
	AddSection(1, "posts", Lang.T("My posts"), Theme.IC_POSTS, total)
	AddSection(2, "settings", Lang.T("Settings"), Theme.IC_SETTINGS, "")
	AddSection(3, "about", Lang.T("About"), Theme.IC_ABOUT, "")
End Sub

Private Sub AddSection (Position As Int, Key As String, Title As String, Icon As Int, Total As String)
	Dim width As Int = SIDE_WIDTH - 24dip
	Dim selected As Boolean = (Position = 0)
	Dim back As Int = Theme.SideBack
	Dim color As Int = Theme.TextMain
	Dim row As Int = Theme.RowText
	If selected Then
		back = Theme.AccentSoft
		color = Theme.Accent
		row = Theme.RowAccent
	End If
	Dim p As B4XView = Kit.CreateClickable(Me, "Go_Section", Key, back, Theme.SurfaceHover, Theme.CLEAR, 8dip)
	Side.AddView(p, 12dip, 138dip + Position * 52dip, width, 48dip)
	p.AddView(Kit.CreateIcon(Icon, row, 20dip), 14dip, 14dip, 20dip, 20dip)
	p.AddView(Kit.CreateLabel(Title, 14, color, False, "CENTER", "LEFT"), 46dip, 0, width - 100dip, 48dip)
	If Total <> "" Then p.AddView(Kit.CreateLabel(Total, 12, Theme.TextMuted, True, "CENTER", "RIGHT"), width - 54dip, 0, 38dip, 48dip)
	If selected Then p.AddView(Kit.CreateCard(Theme.PRIMARY, Theme.PRIMARY, 2dip), width - 4dip, 12dip, 4dip, 24dip)
End Sub

Private Sub Open_Side (Value As Object)
	If SideOpen Then Return
	SideOpen = True
	Shade.BringToFront
	Side.BringToFront
	Side.Visible = True
	Shade.Visible = True
End Sub

Private Sub Close_Side (Value As Object)
	If SideOpen = False Then Return
	SideOpen = False
	Shade.Visible = False
	Side.Visible = False
End Sub

Private Sub Ignore_Side (Value As Object)
End Sub

Private Sub Go_Section (Key As Object)
	Close_Side("")
	If Key = "editor" Then Return
	B4XPages.ShowPage(Key)
End Sub

Private Sub New_Post (Value As Object)
	Close_Side("")
	KeepCurrent
	State.StartNew
	UndoSteps.Clear
	RedoSteps.Clear
	LastKey = ""
	State.Save
	B4XPages.ShowPage("text")
End Sub

'Puts the current work in My posts, when it has changes that are not there.
Public Sub KeepCurrent
	If Changed = False Then Return
	Posts.Store(State, Renderer.Export(State, 0.5), Media)
	Changed = False
End Sub

Public Sub OpenPost (Id As Long)
	KeepCurrent
	Posts.Open(Id, State)
	LoadBackPhoto
	UndoSteps.Clear
	RedoSteps.Clear
	LastKey = ""
	State.Save
End Sub

'The current post was deleted from the list. It stays in the editor as a new one.
Public Sub ForgetPost (Id As Long)
	If State.PostId = Id Then State.PostId = 0
End Sub
#End Region

#Region Undo
'Keeps the post as it is, before a change. Changes of the same kind in a short time count as one.
Public Sub Remember (Key As String)
	If Key = LastKey And DateTime.Now - LastTime < 1200 Then
		LastTime = DateTime.Now
		Return
	End If
	LastKey = Key
	LastTime = DateTime.Now
	UndoSteps.Add(State.ToMap)
	If UndoSteps.Size > 40 Then UndoSteps.RemoveAt(0)
	RedoSteps.Clear
	Changed = True
	ShowUndo
End Sub

Private Sub Undo_Change (Value As Object)
	MoveStep(UndoSteps, RedoSteps)
End Sub

Private Sub Redo_Change (Value As Object)
	MoveStep(RedoSteps, UndoSteps)
End Sub

Private Sub MoveStep (Source As List, Target As List)
	If Source.Size = 0 Then Return
	Target.Add(State.ToMap)
	Dim id As Long = State.PostId
	State.FromMap(Source.Get(Source.Size - 1))
	State.PostId = id
	If Renderer.HasPhoto = False Then State.UsePhoto = False
	Source.RemoveAt(Source.Size - 1)
	LastKey = ""
	Changed = True
	BuildTools
	BuildPreview
	ShowUndo
End Sub

Private Sub ShowUndo
	If btnUndo.IsInitialized = False Then Return
	btnUndo.Alpha = IIf(UndoSteps.Size > 0, 1, 0.35)
	btnRedo.Alpha = IIf(RedoSteps.Size > 0, 1, 0.35)
End Sub
#End Region

#Region Tools
Private Sub BuildTools
	Tools.RemoveAllViews
	Chips.Initialize
	SliderValues.Initialize
	Dim isCode As Boolean = (State.PostStyle = State.STYLE_CODE)
	Dim y As Int = 10dip
	Select CurrentTab
		Case TAB_STYLE
			y = AddChipRow(y, "style", Array As String(Lang.T("Post"), Lang.T("Quote"), Lang.T("Poster"), Lang.T("Code")))
			If isCode Then
				y = AddChipRow(y, "language", CodeColors.Languages)
				y = AddSlider(y, "codesize", Lang.T("Size"), 56, State.CodeSize - 16)
				y = AddChipRow(y, "numbers", Array As String(Lang.T("No line numbers"), Lang.T("Line numbers")))
			Else
				Dim fontNames(Renderer.Fonts.Size) As String
				For i = 0 To Renderer.Fonts.Size - 1
					Dim fp As FontPair = Renderer.Fonts.Get(i)
					fontNames(i) = fp.Caption
				Next
				y = AddChipRow(y, "font", fontNames)
				y = AddAlignRow(y)
				y = AddSlider(y, "textsize", Lang.T("Size"), 100, State.TextSize - 20)
			End If
			y = AddToolButton(y, "Surprise_Me", Lang.T("Surprise me"), Theme.IC_SHUFFLE)
		Case TAB_HIGHLIGHT
			If isCode Then
				y = AddHint(y, Lang.T("The code style colours the words by itself, following the language chosen in Style."))
			Else
				y = AddHint(y, Lang.T("Tap the words to highlight."))
				Dim words As List = Markup.Words(State.Message)
				Dim wordNames(words.Size) As String
				For i = 0 To words.Size - 1
					wordNames(i) = words.Get(i)
				Next
				y = AddChipRow(y, "word", wordNames)
				y = AddChipRow(y, "highlight", Array As String(Lang.T("Color"), Lang.T("Marker"), Lang.T("Underline"), Lang.T("Bold")))
				y = AddSwatchRow(y, 0, "highlightcolor")
			End If
		Case TAB_CARD
			y = AddSwatchRow(y, 0, "cardcolor")
			y = AddSlider(y, "cardopacity", Lang.T("Opacity"), 100, State.CardOpacity)
			y = AddSlider(y, "cardradius", Lang.T("Corners"), 80, State.CardRadius)
			y = AddToolButton(y, "Center_Card", Lang.T("Center the card"), Theme.IC_CENTER)
			If isCode = False And State.PostStyle <> State.STYLE_POSTER Then
				y = AddChipRow(y, "verified", Array As String(Lang.T("No badge"), Lang.T("Badge")))
				If State.Verified Then y = AddSwatchRow(y, 0, "badgecolor")
			End If
		Case TAB_BACK
			Tools.AddView(Kit.CreateButton(Me, "Choose_Photo", "", Lang.T("Photo"), Theme.IC_IMAGE, "soft", 96dip, 44dip), 12dip, y + 3dip, 96dip, 44dip)
			y = AddSwatchRow(y, 112dip, "gradient")
			y = AddSlider(y, "brightness", Lang.T("Brightness"), 200, State.Brightness + 100)
			If State.UsePhoto Then
				y = AddSlider(y, "blur", Lang.T("Blur"), 100, State.BlurLevel)
				y = AddSlider(y, "zoom", Lang.T("Zoom"), 300, State.PhotoZoom - 100)
				y = AddHint(y, Lang.T("Drag the image to move the photo."))
			End If
		Case TAB_FORMAT
			y = AddChipRow(y, "format", Array As String("1:1", "4:5", "9:16", "16:9"))
			y = AddHint(y, Lang.T("1:1 and 4:5 for posts, 9:16 for status and stories, 16:9 for covers and slides."))
	End Select
	ToolScroll.Panel.Height = Max(TOOLS_H, y + 6dip)
	StyleChips
End Sub

Private Sub AddHint (Top As Int, Text As String) As Int
	Tools.AddView(Kit.CreateLabel(Text, 13, Theme.TextMuted, False, "CENTER", "LEFT"), 16dip, Top, Root.Width - 32dip, 36dip)
	Return Top + 40dip
End Sub

Private Sub AddToolButton (Top As Int, Action As String, Text As String, Icon As Int) As Int
	Dim w As Int = Root.Width - 24dip
	Tools.AddView(Kit.CreateButton(Me, Action, "", Text, Icon, "soft", w, 44dip), 12dip, Top + 2dip, w, 44dip)
	Return Top + 52dip
End Sub

Private Sub NewRow (Top As Int, Left As Int, RowHeight As Int) As HorizontalScrollView
	Dim hsv As HorizontalScrollView
	hsv.Initialize(Root.Width, "")
	Tools.AddView(hsv, Left, Top, Root.Width - Left, RowHeight)
	hsv.Panel.Color = Colors.Transparent
	Dim jo As JavaObject = hsv
	jo.RunMethod("setHorizontalScrollBarEnabled", Array(False))
	Return hsv
End Sub

Private Sub AddChipRow (Top As Int, GroupName As String, Captions() As String) As Int
	Dim row As HorizontalScrollView = NewRow(Top, 0, 44dip)
	Dim x As Int = 12dip
	For i = 0 To Captions.Length - 1
		Dim font As B4XFont = xui.CreateDefaultBoldFont(14)
		If GroupName = "font" Then
			Dim fp As FontPair = Renderer.Fonts.Get(i)
			font = xui.CreateFont(fp.Bold, 14)
		End If
		Dim chipW As Int = Max(56dip, Captions(i).Length * 8.4dip + 30dip)
		Dim face As B4XView = NewChip(Captions(i))
		face.Font = font
		row.Panel.AddView(face, x, 2dip, chipW, 40dip)
		RegisterChip(face, face, GroupName, i, False)
		x = x + chipW + 8dip
	Next
	row.Panel.Width = x + 4dip
	Return Top + 48dip
End Sub

Private Sub NewChip (Text As String) As B4XView
	Dim lbl As Label
	lbl.Initialize("chip")
	Dim x As B4XView = lbl
	x.Text = Text
	x.SetTextAlignment("CENTER", "CENTER")
	Return x
End Sub

Private Sub AddAlignRow (Top As Int) As Int
	Dim icons() As Int = Array As Int(Theme.IC_ALIGN_LEFT, Theme.IC_ALIGN_CENTER, Theme.IC_ALIGN_RIGHT)
	Dim names() As String = Array As String("Left", "Center", "Right")
	For i = 0 To 2
		Dim face As B4XView = NewChip("")
		Tools.AddView(Kit.Describe(face, Lang.T(names(i))), 12dip + i * 50dip, Top + 2dip, 46dip, 40dip)
		Tools.AddView(Kit.CreateIcon(icons(i), Theme.RowText, 20dip), 25dip + i * 50dip, Top + 12dip, 20dip, 20dip)
		RegisterChip(face, face, "align", i, False)
	Next
	Dim tones() As String = Array As String(Lang.T("Auto"), Lang.T("White"), Lang.T("Black"))
	Dim left As Int = 172dip
	Dim toneW As Int = (Root.Width - left - 8dip) / 3
	For i = 0 To 2
		Dim tone As B4XView = NewChip(tones(i))
		tone.Font = xui.CreateDefaultBoldFont(13)
		Tools.AddView(tone, left + i * toneW, Top + 2dip, toneW - 4dip, 40dip)
		RegisterChip(tone, tone, "tone", i, False)
	Next
	Return Top + 48dip
End Sub

Private Sub AddSwatchRow (Top As Int, Left As Int, GroupName As String) As Int
	Dim row As HorizontalScrollView = NewRow(Top, Left, 50dip)
	Dim solid() As Int = Ui.CardColors
	If GroupName = "badgecolor" Then solid = Ui.BadgeColors
	If GroupName = "highlightcolor" Then solid = Ui.HighlightColors
	Dim count As Int = solid.Length
	If GroupName = "gradient" Then count = Ui.GRADIENT_COUNT
	Dim x As Int = 8dip
	For i = 0 To count - 1
		Dim ring As B4XView = xui.CreatePanel("")
		row.Panel.AddView(ring, x, 2dip, 46dip, 46dip)
		Dim dot As Label
		dot.Initialize("chip")
		If GroupName = "gradient" Then
			Dim gd As GradientDrawable
			gd.Initialize("TL_BR", Ui.GradientColors(i))
			gd.CornerRadius = 18dip
			dot.Background = gd
		Else
			Dim cd As ColorDrawable
			cd.Initialize2(solid(i), 18dip, 1dip, Theme.Line)
			dot.Background = cd
		End If
		row.Panel.AddView(Kit.Describe(dot, Lang.F("Color {1}", i + 1)), x + 5dip, 7dip, 36dip, 36dip)
		RegisterChip(ring, dot, GroupName, i, True)
		x = x + 48dip
	Next
	row.Panel.Width = x + 8dip
	Return Top + 54dip
End Sub

Private Sub RegisterChip (Ring As B4XView, Face As B4XView, GroupName As String, Index As Int, IsSwatch As Boolean)
	Dim info As ChipInfo
	info.Initialize
	info.Ring = Ring
	info.Face = Face
	info.GroupName = GroupName
	info.Index = Index
	info.IsSwatch = IsSwatch
	Face.Tag = info
	Chips.Add(info)
End Sub

Private Sub StyleChips
	For Each info As ChipInfo In Chips
		Dim selected As Boolean = IsOn(info)
		If info.IsSwatch Then
			If selected Then
				info.Ring.SetColorAndBorder(Theme.SideBack, 3dip, Theme.PRIMARY, 23dip)
			Else
				info.Ring.SetColorAndBorder(Theme.SideBack, 0, Theme.SideBack, 23dip)
			End If
		Else If selected Then
			info.Face.SetColorAndBorder(Theme.AccentSoft, 1dip, Theme.Accent, 20dip)
			info.Face.TextColor = Theme.Accent
		Else
			info.Face.SetColorAndBorder(Theme.Surface, 1dip, Theme.Line, 20dip)
			info.Face.TextColor = Theme.TextMain
		End If
	Next
End Sub

Private Sub IsOn (info As ChipInfo) As Boolean
	Select info.GroupName
		Case "style"
			Return State.PostStyle = info.Index
		Case "font"
			Return State.FontIndex = info.Index
		Case "align"
			Return State.TextAlign = info.Index
		Case "tone"
			Return State.TextTone = info.Index
		Case "language"
			Return State.CodeLanguage = info.Index
		Case "numbers"
			Return State.LineNumbers = (info.Index = 1)
		Case "word"
			Return Markup.IsWordOn(State.Message, info.Index)
		Case "highlight"
			Return State.HighlightKind = info.Index
		Case "highlightcolor"
			Return State.HighlightColor = info.Index
		Case "cardcolor"
			Return State.CardColor = info.Index
		Case "verified"
			Return State.Verified = (info.Index = 1)
		Case "badgecolor"
			Return State.BadgeColor = info.Index
		Case "gradient"
			Return State.UsePhoto = False And State.Gradient = info.Index
		Case "format"
			Return State.FormatIndex = info.Index
	End Select
	Return False
End Sub

Private Sub chip_Click
	Dim face As B4XView = Sender
	Dim info As ChipInfo = face.Tag
	Remember(info.GroupName)
	Dim rebuild As Boolean = False
	Select info.GroupName
		Case "style"
			State.PostStyle = info.Index
			'a quote reads best centered, the others from the left
			State.TextAlign = 0
			If info.Index = State.STYLE_QUOTE Then State.TextAlign = 1
			rebuild = True
		Case "font"
			State.FontIndex = info.Index
		Case "align"
			State.TextAlign = info.Index
		Case "tone"
			State.TextTone = info.Index
		Case "language"
			State.CodeLanguage = info.Index
		Case "numbers"
			State.LineNumbers = (info.Index = 1)
		Case "word"
			State.Message = Markup.ToggleWord(State.Message, info.Index)
		Case "highlight"
			State.HighlightKind = info.Index
		Case "highlightcolor"
			State.HighlightColor = info.Index
		Case "cardcolor"
			State.CardColor = info.Index
		Case "verified"
			State.Verified = (info.Index = 1)
			rebuild = True
		Case "badgecolor"
			State.BadgeColor = info.Index
		Case "gradient"
			State.Gradient = info.Index
			rebuild = State.UsePhoto
			State.UsePhoto = False
		Case "format"
			State.FormatIndex = info.Index
			BuildPreview
	End Select
	If rebuild Then
		Dim place As Int = ToolScroll.ScrollPosition
		BuildTools
		ToolScroll.ScrollPosition = place
	Else
		StyleChips
	End If
	DrawPreview
End Sub

Private Sub AddSlider (Top As Int, Key As String, Caption As String, MaxValue As Int, Value As Int) As Int
	Tools.AddView(Kit.CreateLabel(Caption, 13, Theme.TextMuted, False, "CENTER", "LEFT"), 16dip, Top, 84dip, 44dip)
	Dim number As B4XView = Kit.CreateLabel("", 13, Theme.TextMain, True, "CENTER", "RIGHT")
	Tools.AddView(number, Root.Width - 62dip, Top, 46dip, 44dip)
	SliderValues.Put(Key, number)
	Dim sb As SeekBar
	sb.Initialize("slider")
	sb.Max = MaxValue
	sb.Value = Value
	sb.Tag = Key
	Tools.AddView(Kit.Describe(sb, Caption), 100dip, Top, Root.Width - 166dip, 44dip)
	number.Text = SliderText(Key)
	Return Top + 46dip
End Sub

Private Sub SliderText (Key As String) As String
	Select Key
		Case "textsize"
			Return State.TextSize
		Case "codesize"
			Return State.CodeSize
		Case "cardopacity"
			Return State.CardOpacity & "%"
		Case "cardradius"
			Return State.CardRadius
		Case "brightness"
			Return State.Brightness
		Case "blur"
			Return State.BlurLevel
		Case "zoom"
			Return State.PhotoZoom & "%"
	End Select
	Return ""
End Sub

Private Sub slider_ValueChanged (Value As Int, UserChanged As Boolean)
	If UserChanged = False Then Return
	Dim sb As SeekBar = Sender
	Dim key As String = sb.Tag
	Remember(key)
	Select key
		Case "textsize"
			State.TextSize = Value + 20
		Case "codesize"
			State.CodeSize = Value + 16
		Case "cardopacity"
			State.CardOpacity = Value
		Case "cardradius"
			State.CardRadius = Value
		Case "brightness"
			State.Brightness = Value - 100
		Case "blur"
			State.BlurLevel = Value
		Case "zoom"
			State.PhotoZoom = Value + 100
	End Select
	Dim number As B4XView = SliderValues.Get(key)
	number.Text = SliderText(key)
	DrawPreview
End Sub

Private Sub Center_Card (Value As Object)
	Remember("center")
	State.CardX = 0.5
	State.CardY = 0.5
	DrawPreview
	Kit.Tick(Preview)
End Sub

'Another look for the same words.
Private Sub Surprise_Me (Value As Object)
	Remember("surprise" & DateTime.Now)
	'dark cards go with any gradient; the light ones are left to be chosen by hand
	Dim cards() As Int = Array As Int(0, 1, 2, 3, 4, 5, 6)
	State.CardColor = cards(Rnd(0, cards.Length))
	State.Gradient = Rnd(0, Ui.GRADIENT_COUNT)
	State.UsePhoto = False
	State.FontIndex = Rnd(0, Renderer.Fonts.Size)
	State.CardRadius = Rnd(0, 9) * 8
	State.CardOpacity = 100 - Rnd(0, 4) * 5
	State.TextTone = 0
	State.HighlightKind = Rnd(0, 3)
	If State.HighlightKind <> 1 Then
		'a color that can be read on the card: bright on dark, strong on light
		Dim bright() As Int = Array As Int(0, 1, 2, 3, 4, 5)
		State.HighlightColor = bright(Rnd(0, bright.Length))
		If State.CardColor = 2 Or State.CardColor = 3 Then State.HighlightColor = 6
	Else
		State.HighlightColor = Rnd(0, 7)
	End If
	Dim place As Int = ToolScroll.ScrollPosition
	BuildTools
	ToolScroll.ScrollPosition = place
	DrawPreview
End Sub
#End Region

#Region Preview
Private Sub BuildPreview
	If PreviewReady Then
		PreviewReady = False
		PreviewCanvas.Release
	End If
	Stage.RemoveAllViews
	Dim size() As Int = Ui.FormatSize(State.FormatIndex)
	Dim fit As Float = Min((Stage.Width - 32dip) / size(0), (Stage.Height - 20dip) / size(1))
	If fit <= 0 Then Return
	Dim pw As Int = size(0) * fit
	Dim ph As Int = size(1) * fit
	ShowGuides = False
	Preview = xui.CreatePanel("preview")
	Stage.AddView(Preview, (Stage.Width - pw) / 2, (Stage.Height - ph) / 2, pw, ph)
	PreviewCanvas.Initialize(Preview)
	PreviewReady = True
	DrawPreview
End Sub

Private Sub DrawPreview
	If PreviewReady = False Then Return
	Renderer.Draw(PreviewCanvas, Preview.Width, Preview.Height, State, False)
	If ShowGuides Then DrawGuides
	PreviewCanvas.Invalidate
End Sub

'Middle lines while the card moves: thin when it is away from the middle, strong when it is centered.
Private Sub DrawGuides
	Dim w As Float = Preview.Width
	Dim h As Float = Preview.Height
	DrawGuide(w / 2, 0, w / 2, h, CenteredX)
	DrawGuide(0, h / 2, w, h / 2, CenteredY)
End Sub

Private Sub DrawGuide (X1 As Float, Y1 As Float, X2 As Float, Y2 As Float, Centered As Boolean)
	'a dark edge keeps the line visible over light backgrounds
	If Centered Then
		PreviewCanvas.DrawLine(X1, Y1, X2, Y2, 0x99000000, 4dip)
		PreviewCanvas.DrawLine(X1, Y1, X2, Y2, 0xFFFF7A45, 2dip)
	Else
		PreviewCanvas.DrawLine(X1, Y1, X2, Y2, 0x55000000, 3dip)
		PreviewCanvas.DrawLine(X1, Y1, X2, Y2, 0xB3FFFFFF, 1dip)
	End If
End Sub

'Tap: edit the text. Drag: move the card, or the photo while the background tab is open.
Private Sub preview_Touch (Action As Int, X As Float, Y As Float)
	Dim movePhoto As Boolean = CurrentTab = TAB_BACK And State.UsePhoto
	Select Action
		Case Preview.TOUCH_ACTION_DOWN
			TouchX = X
			TouchY = Y
			Dragging = False
			If movePhoto Then
				StartA = State.PhotoX
				StartB = State.PhotoY
			Else
				'start from where the card really is, it may have been kept inside the image
				Dim r As B4XRect = Renderer.CardRect
				StartA = r.CenterX / Preview.Width
				StartB = r.CenterY / Preview.Height
			End If
		Case Preview.TOUCH_ACTION_MOVE
			Dim dx As Float = X - TouchX
			Dim dy As Float = Y - TouchY
			If Dragging = False And Abs(dx) < 8dip And Abs(dy) < 8dip Then Return
			If Dragging = False Then
				Dragging = True
				Remember("move" & DateTime.Now)
				ShowGuides = Not(movePhoto)
				CenteredX = False
				CenteredY = False
			End If
			If movePhoto Then
				Dim extra() As Float = Renderer.PhotoOverflow(Preview.Width, Preview.Height, State)
				If extra(0) > 1 Then State.PhotoX = Max(0, Min(1, StartA - dx / extra(0)))
				If extra(1) > 1 Then State.PhotoY = Max(0, Min(1, StartB - dy / extra(1)))
			Else
				State.CardX = Snap(StartA + dx / Preview.Width)
				State.CardY = Snap(StartB + dy / Preview.Height)
				Dim wasX As Boolean = CenteredX
				Dim wasY As Boolean = CenteredY
				CenteredX = (State.CardX = 0.5)
				CenteredY = (State.CardY = 0.5)
				If (CenteredX And wasX = False) Or (CenteredY And wasY = False) Then Kit.Tick(Preview)
			End If
			DrawPreview
		Case Preview.TOUCH_ACTION_UP
			Dim wasTap As Boolean = Not(Dragging)
			Dragging = False
			If ShowGuides Then
				ShowGuides = False
				DrawPreview
			End If
			If wasTap Then Edit_Text("")
	End Select
End Sub

'Sticks to the middle when the card is close to it.
Private Sub Snap(Value As Float) As Float
	If Abs(Value - 0.5) < 0.02 Then Return 0.5
	Return Max(0, Min(1, Value))
End Sub
#End Region

#Region Save and share
Private Sub Choose_Photo (Value As Object)
	Chooser.Initialize("chooser")
	Chooser.Show("image/*", Lang.T("Choose a background photo"))
End Sub

Private Sub chooser_Result (Success As Boolean, Dir As String, FileName As String)
	If Success = False Then Return
	Try
		Dim bmp As B4XBitmap = Media.LoadPicture(Dir, FileName, 2880)
		Media.WriteImage(bmp, File.DirInternal, "background.jpg", "JPEG")
		Remember("photo")
		Renderer.UseBackPhoto(bmp)
		State.UsePhoto = True
		State.PhotoZoom = 100
		State.PhotoX = 0.5
		State.PhotoY = 0.5
	Catch
		Log(LastException)
		Kit.ShowToast(Lang.T("This photo could not be opened. Choose another one."))
		Return
	End Try
	State.Save
	BuildTools
	DrawPreview
End Sub

Private Sub Save_Image (Value As Object)
	If Busy Then Return
	Busy = True
	'the message appears before the work, which can take a second or two
	Kit.ShowToast(Lang.T("Preparing the image in high definition..."))
	Sleep(60)
	Dim picture As B4XBitmap = Renderer.Export(State, Renderer.HdScale)
	Posts.Store(State, picture, Media)
	Changed = False
	State.Save
	Wait For (Media.SaveToGallery(picture, FinalFormat)) Complete (Address As String)
	Busy = False
	Kit.HideToast
	If Address = "" Then
		'on older versions the user can simply give up choosing the folder
		If Media.UsesPicker = False Then Kit.ShowToast(Lang.T("Could not save. Check the free space."))
		Return
	End If
	Select Prefs.GetValue("after_save", "ask")
		Case "open"
			ShowSaved(Address)
		Case "nothing"
			Kit.ShowToast(Lang.T("Image saved in the gallery."))
		Case Else
			Kit.Ask(Theme.IC_OK, Lang.T("Image saved"), Lang.T("It is in the gallery, in the Quotey folder. Open it now?"), Lang.T("Open"), Lang.T("Not now"), Lang.T("Don't show this question again"), Me, "Saved_Answer", Address)
	End Select
End Sub

'With the box ticked, the answer becomes the rule. It can be changed in Settings.
Private Sub Saved_Answer (Choice As Object)
	Dim m As Map = Choice
	Dim yes As Boolean = m.Get("yes")
	If m.Get("ticked") = True Then
		If yes Then Prefs.PutValue("after_save", "open") Else Prefs.PutValue("after_save", "nothing")
		If yes = False Then Kit.ShowToast(Lang.T("You can change this in Settings."))
	End If
	If yes Then ShowSaved(m.Get("value"))
End Sub

Private Sub ShowSaved (Address As String)
	If Media.OpenImage(Address) = False Then Kit.ShowToast(Lang.T("There is no app to open this."))
End Sub

'Without loss for drawn backgrounds. A photo in PNG would be very heavy, so it goes in JPEG of high quality.
Private Sub FinalFormat As String
	If State.UsePhoto Then Return "JPEG"
	Return "PNG"
End Sub

Private Sub Share_Image (Value As Object)
	If Busy Then Return
	Busy = True
	'the message appears before the work, which can take a second or two
	Kit.ShowToast(Lang.T("Preparing the image in high definition..."))
	Sleep(60)
	Dim picture As B4XBitmap = Renderer.Export(State, Renderer.HdScale)
	Posts.Store(State, picture, Media)
	Changed = False
	State.Save
	Media.Share(picture, FinalFormat)
	Busy = False
	Kit.HideToast
End Sub

Public Sub EditAvatar
	B4XPages.ShowPage("avatar")
	PageAvatar.PickPhoto
End Sub
#End Region
