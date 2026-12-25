B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.7
@EndOfDesignText@
'Editor: live preview on top, tools for the selected tab below it.
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Public State As PostState
	Public Renderer As PostRenderer
	Public Media As MediaStoreHelper
	Private PageText As TextPage
	Private PageAvatar As AvatarPage
	Private PageAbout As AboutPage

	Private Const BAR_H As Int = 56dip
	Private Const TOOLS_H As Int = 200dip
	Private Const TABS_H As Int = 60dip
	Private Const TAB_TEXT As Int = 0
	Private Const TAB_STYLE As Int = 1
	Private Const TAB_CARD As Int = 2
	Private Const TAB_BACK As Int = 3
	Private Const TAB_FORMAT As Int = 4

	Private Stage As B4XView
	Private Preview As B4XView
	Private PreviewCanvas As B4XCanvas
	Private PreviewReady As Boolean
	Private Tools As B4XView
	Private TabBar As B4XView
	Private TabIcons As List
	Private TabCaptions As List
	Private CurrentTab As Int = TAB_STYLE

	Private Chips As List
	Type ChipInfo (Ring As B4XView, Face As B4XView, GroupName As String, Index As Int, IsSwatch As Boolean)
	Private SliderValues As Map

	Private TouchX, TouchY As Float
	Private StartA, StartB As Float
	Private Dragging As Boolean
	Private Busy As Boolean
	Private Chooser As ContentChooser
End Sub

Public Sub Initialize
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.Color = Ui.BG
	State.Initialize
	Renderer.Initialize
	Media.Initialize
	If File.Exists(File.DirInternal, "background.jpg") Then
		Renderer.UseBackPhoto(xui.LoadBitmap(File.DirInternal, "background.jpg"))
	Else
		State.UsePhoto = False
	End If
	If File.Exists(File.DirInternal, "avatar.jpg") Then
		Renderer.UseAvatar(xui.LoadBitmap(File.DirInternal, "avatar.jpg"))
	End If
	PageText.Initialize
	PageAvatar.Initialize
	PageAbout.Initialize
	B4XPages.AddPage("text", PageText)
	B4XPages.AddPage("avatar", PageAvatar)
	B4XPages.AddPage("about", PageAbout)
	BuildPage
End Sub

Private Sub B4XPage_Appear
	DrawPreview
End Sub

Private Sub B4XPage_Resize (Width As Int, Height As Int)
	If State.IsInitialized And Stage.IsInitialized Then BuildPage
End Sub

Private Sub B4XPage_Disappear
	State.Save
End Sub

Private Sub B4XPage_Background
	State.Save
End Sub

#Region Page structure
Private Sub BuildPage
	If Root.Width = 0 Or Root.Height = 0 Then Return
	Root.RemoveAllViews
	Dim w As Int = Root.Width
	Dim h As Int = Root.Height

	Dim title As B4XView = NewLabel("", "Quotey", 22, Ui.FG, True)
	title.SetTextAlignment("CENTER", "LEFT")
	Root.AddView(title, 20dip, 0, 140dip, BAR_H)
	Root.AddView(NewIcon("btnAbout", 0xE88F, 24, Ui.MUTED), w - 212dip, 4dip, 48dip, 48dip)
	Root.AddView(NewIcon("btnShare", 0xE80D, 24, Ui.FG), w - 164dip, 4dip, 48dip, 48dip)
	Dim btnSave As B4XView = NewLabel("btnSave", Ui.T("Guardar", "Save"), 15, Ui.ON_ACCENT, True)
	btnSave.SetTextAlignment("CENTER", "CENTER")
	btnSave.SetColorAndBorder(Ui.ACCENT, 0, 0, 20dip)
	Root.AddView(btnSave, w - 108dip, 8dip, 92dip, 40dip)

	Stage = xui.CreatePanel("")
	Stage.Color = Ui.BG
	Root.AddView(Stage, 0, BAR_H, w, h - BAR_H - TOOLS_H - TABS_H)
	Tools = xui.CreatePanel("")
	Tools.Color = Ui.SURFACE
	Root.AddView(Tools, 0, h - TOOLS_H - TABS_H, w, TOOLS_H)
	TabBar = xui.CreatePanel("")
	TabBar.Color = Ui.SURFACE
	Root.AddView(TabBar, 0, h - TABS_H, w, TABS_H)

	BuildTabs
	BuildTools
	BuildPreview
End Sub

Private Sub BuildTabs
	TabIcons.Initialize
	TabCaptions.Initialize
	Dim line As B4XView = xui.CreatePanel("")
	line.Color = Ui.SURFACE_HIGH
	TabBar.AddView(line, 0, 0, TabBar.Width, 1dip)
	Dim codes() As Int = Array As Int(0xE264, 0xE3AE, 0xE069, 0xE3F4, 0xE85B)
	Dim names() As String = Array As String(Ui.T("Texto", "Text"), Ui.T("Estilo", "Style"), Ui.T("Cartão", "Card"), Ui.T("Fundo", "Background"), Ui.T("Formato", "Format"))
	Dim tw As Int = TabBar.Width / 5
	For i = 0 To 4
		Dim icon As B4XView = NewIcon("", codes(i), 22, Ui.MUTED)
		TabBar.AddView(icon, i * tw, 6dip, tw, 28dip)
		Dim cap As B4XView = NewLabel("", names(i), 11, Ui.MUTED, False)
		cap.SetTextAlignment("CENTER", "CENTER")
		TabBar.AddView(cap, i * tw, 34dip, tw, 18dip)
		Dim hit As B4XView = xui.CreatePanel("tab")
		hit.Color = xui.Color_Transparent
		hit.Tag = i
		TabBar.AddView(hit, i * tw, 0, tw, TABS_H)
		TabIcons.Add(icon)
		TabCaptions.Add(cap)
	Next
	StyleTabs
End Sub

Private Sub StyleTabs
	For i = 0 To 4
		Dim c As Int = Ui.MUTED
		If i = CurrentTab Then c = Ui.ACCENT
		Dim icon As B4XView = TabIcons.Get(i)
		Dim cap As B4XView = TabCaptions.Get(i)
		icon.TextColor = c
		cap.TextColor = c
	Next
End Sub

Private Sub tab_Click
	Dim hit As B4XView = Sender
	Dim index As Int = hit.Tag
	If index = TAB_TEXT Then
		B4XPages.ShowPage("text")
		Return
	End If
	CurrentTab = index
	StyleTabs
	BuildTools
End Sub

Private Sub BuildTools
	Tools.RemoveAllViews
	Chips.Initialize
	SliderValues.Initialize
	Select CurrentTab
		Case TAB_STYLE
			AddChipRow(6dip, "style", Array As String(Ui.T("Publicação", "Post"), Ui.T("Citação", "Quote"), Ui.T("Cartaz", "Poster")))
			Dim fontNames(Renderer.Fonts.Size) As String
			For i = 0 To Renderer.Fonts.Size - 1
				Dim fp As FontPair = Renderer.Fonts.Get(i)
				fontNames(i) = fp.Caption
			Next
			AddChipRow(54dip, "font", fontNames)
			AddAlignRow(102dip)
			AddSlider(150dip, "textsize", Ui.T("Tamanho", "Size"), 100, State.TextSize - 20)
		Case TAB_CARD
			AddSwatchRow(4dip, 0, "cardcolor")
			AddSlider(58dip, "cardopacity", Ui.T("Opacidade", "Opacity"), 100, State.CardOpacity)
			AddSlider(102dip, "cardradius", Ui.T("Cantos", "Corners"), 80, State.CardRadius)
			AddChipRow(150dip, "verified", Array As String(Ui.T("Sem selo", "No badge"), Ui.T("Com selo", "Badge")))
		Case TAB_BACK
			Dim btnPhoto As B4XView = NewLabel("btnPhoto", Ui.T("Foto", "Photo"), 14, Ui.FG, True)
			btnPhoto.SetTextAlignment("CENTER", "CENTER")
			btnPhoto.SetColorAndBorder(Ui.SURFACE_HIGH, 0, 0, 20dip)
			Tools.AddView(btnPhoto, 12dip, 9dip, 76dip, 40dip)
			AddSwatchRow(4dip, 92dip, "gradient")
			AddSlider(58dip, "brightness", Ui.T("Brilho", "Brightness"), 200, State.Brightness + 100)
			If State.UsePhoto Then
				AddSlider(102dip, "blur", Ui.T("Desfoque", "Blur"), 100, State.BlurLevel)
				AddSlider(146dip, "zoom", "Zoom", 300, State.PhotoZoom - 100)
			End If
		Case TAB_FORMAT
			AddChipRow(20dip, "format", Array As String("1:1", "4:5", "9:16", "16:9"))
			Dim hint As B4XView = NewLabel("", Ui.T("1:1 e 4:5 para publicações, 9:16 para estados e stories, 16:9 para capas e apresentações.", "1:1 and 4:5 for posts, 9:16 for stories, 16:9 for covers and slides."), 14, Ui.MUTED, False)
			hint.SetTextAlignment("TOP", "LEFT")
			Tools.AddView(hint, 20dip, 80dip, Tools.Width - 40dip, 80dip)
	End Select
	StyleChips
End Sub
#End Region

#Region Tool controls
Private Sub NewRow(Top As Int, Left As Int, RowHeight As Int) As HorizontalScrollView
	Dim hsv As HorizontalScrollView
	hsv.Initialize(Tools.Width, "")
	Tools.AddView(hsv, Left, Top, Tools.Width - Left, RowHeight)
	hsv.Panel.Color = Colors.Transparent
	Return hsv
End Sub

Private Sub AddChipRow(Top As Int, GroupName As String, Captions() As String)
	Dim row As HorizontalScrollView = NewRow(Top, 0, 44dip)
	Dim x As Int = 12dip
	For i = 0 To Captions.Length - 1
		Dim chipW As Int = Max(68dip, Captions(i).Length * 9dip + 32dip)
		Dim face As B4XView = NewLabel("chip", Captions(i), 14, Ui.FG, True)
		If GroupName = "font" Then
			Dim fp As FontPair = Renderer.Fonts.Get(i)
			face.Font = xui.CreateFont(fp.Bold, 14)
		End If
		face.SetTextAlignment("CENTER", "CENTER")
		row.Panel.AddView(face, x, 2dip, chipW, 40dip)
		RegisterChip(face, face, GroupName, i, False)
		x = x + chipW + 8dip
	Next
	row.Panel.Width = x + 4dip
End Sub

Private Sub AddAlignRow(Top As Int)
	Dim codes() As Int = Array As Int(0xE236, 0xE234, 0xE237)
	For i = 0 To 2
		Dim face As B4XView = NewIcon("chip", codes(i), 20, Ui.FG)
		Tools.AddView(face, 12dip + i * 52dip, Top + 2dip, 48dip, 40dip)
		RegisterChip(face, face, "align", i, False)
	Next
	Dim tones() As String = Array As String("Auto", Ui.T("Claro", "Light"), Ui.T("Escuro", "Dark"))
	Dim left As Int = 180dip
	Dim toneW As Int = (Tools.Width - left - 12dip) / 3
	For i = 0 To 2
		Dim tone As B4XView = NewLabel("chip", tones(i), 13, Ui.FG, True)
		tone.SetTextAlignment("CENTER", "CENTER")
		Tools.AddView(tone, left + i * toneW, Top + 2dip, toneW - 4dip, 40dip)
		RegisterChip(tone, tone, "tone", i, False)
	Next
End Sub

Private Sub AddSwatchRow(Top As Int, Left As Int, GroupName As String)
	Dim row As HorizontalScrollView = NewRow(Top, Left, 50dip)
	Dim solid() As Int = Ui.CardColors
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
			cd.Initialize2(solid(i), 18dip, 1dip, Ui.SURFACE_HIGH)
			dot.Background = cd
		End If
		row.Panel.AddView(dot, x + 5dip, 7dip, 36dip, 36dip)
		RegisterChip(ring, dot, GroupName, i, True)
		x = x + 48dip
	Next
	row.Panel.Width = x + 8dip
End Sub

Private Sub RegisterChip(Ring As B4XView, Face As B4XView, GroupName As String, Index As Int, IsSwatch As Boolean)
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
		Dim selected As Boolean = info.Index = SelectedIndex(info.GroupName)
		If info.IsSwatch Then
			If selected Then
				info.Ring.SetColorAndBorder(Ui.SURFACE, 3dip, Ui.ACCENT, 23dip)
			Else
				info.Ring.SetColorAndBorder(Ui.SURFACE, 0, Ui.SURFACE, 23dip)
			End If
		Else If selected Then
			info.Face.SetColorAndBorder(Ui.ACCENT, 0, 0, 20dip)
			info.Face.TextColor = Ui.ON_ACCENT
		Else
			info.Face.SetColorAndBorder(Ui.SURFACE_HIGH, 0, 0, 20dip)
			info.Face.TextColor = Ui.FG
		End If
	Next
End Sub

Private Sub SelectedIndex(GroupName As String) As Int
	Select GroupName
		Case "style"
			Return State.PostStyle
		Case "font"
			Return State.FontIndex
		Case "align"
			Return State.TextAlign
		Case "tone"
			Return State.TextTone
		Case "cardcolor"
			Return State.CardColor
		Case "verified"
			If State.Verified Then Return 1
			Return 0
		Case "gradient"
			If State.UsePhoto Then Return -1
			Return State.Gradient
		Case "format"
			Return State.FormatIndex
	End Select
	Return -1
End Sub

Private Sub chip_Click
	Dim face As B4XView = Sender
	Dim info As ChipInfo = face.Tag
	Select info.GroupName
		Case "style"
			State.PostStyle = info.Index
			'a quote reads best centered, the others from the left
			State.TextAlign = 0
			If info.Index = 1 Then State.TextAlign = 1
		Case "font"
			State.FontIndex = info.Index
		Case "align"
			State.TextAlign = info.Index
		Case "tone"
			State.TextTone = info.Index
		Case "cardcolor"
			State.CardColor = info.Index
		Case "verified"
			State.Verified = info.Index = 1
		Case "gradient"
			State.Gradient = info.Index
			If State.UsePhoto Then
				State.UsePhoto = False
				BuildTools
			End If
		Case "format"
			State.FormatIndex = info.Index
			BuildPreview
	End Select
	StyleChips
	DrawPreview
End Sub

Private Sub AddSlider(Top As Int, Key As String, Caption As String, MaxValue As Int, Value As Int)
	Dim cap As B4XView = NewLabel("", Caption, 13, Ui.MUTED, False)
	cap.SetTextAlignment("CENTER", "LEFT")
	Tools.AddView(cap, 20dip, Top, 84dip, 44dip)
	Dim number As B4XView = NewLabel("", "", 13, Ui.FG, False)
	number.SetTextAlignment("CENTER", "RIGHT")
	Tools.AddView(number, Tools.Width - 60dip, Top, 40dip, 44dip)
	SliderValues.Put(Key, number)
	Dim sb As SeekBar
	sb.Initialize("slider")
	sb.Max = MaxValue
	sb.Value = Value
	sb.Tag = Key
	Tools.AddView(sb, 104dip, Top, Tools.Width - 168dip, 44dip)
	number.Text = SliderText(Key)
End Sub

Private Sub SliderText(Key As String) As String
	Select Key
		Case "textsize"
			Return State.TextSize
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
	Select key
		Case "textsize"
			State.TextSize = Value + 20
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
	Preview = xui.CreatePanel("preview")
	Stage.AddView(Preview, (Stage.Width - pw) / 2, (Stage.Height - ph) / 2, pw, ph)
	PreviewCanvas.Initialize(Preview)
	PreviewReady = True
	DrawPreview
End Sub

Private Sub DrawPreview
	If PreviewReady = False Then Return
	Renderer.Draw(PreviewCanvas, Preview.Width, Preview.Height, State, False)
	PreviewCanvas.Invalidate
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
			Dragging = True
			If movePhoto Then
				Dim extra() As Float = Renderer.PhotoOverflow(Preview.Width, Preview.Height, State)
				If extra(0) > 1 Then State.PhotoX = Max(0, Min(1, StartA - dx / extra(0)))
				If extra(1) > 1 Then State.PhotoY = Max(0, Min(1, StartB - dy / extra(1)))
			Else
				State.CardX = Snap(StartA + dx / Preview.Width)
				State.CardY = Snap(StartB + dy / Preview.Height)
			End If
			DrawPreview
		Case Preview.TOUCH_ACTION_UP
			If Dragging = False Then B4XPages.ShowPage("text")
			Dragging = False
	End Select
End Sub

'Sticks to the middle when the card is close to it.
Private Sub Snap(Value As Float) As Float
	If Abs(Value - 0.5) < 0.015 Then Return 0.5
	Return Max(0, Min(1, Value))
End Sub
#End Region

#Region Actions
Private Sub btnPhoto_Click
	Chooser.Initialize("chooser")
	Chooser.Show("image/*", Ui.T("Escolher foto de fundo", "Choose a background photo"))
End Sub

Private Sub chooser_Result (Success As Boolean, Dir As String, FileName As String)
	If Success = False Then Return
	Try
		Dim bmp As B4XBitmap = Media.LoadPicture(Dir, FileName, 2000)
		Media.WriteImage(bmp, File.DirInternal, "background.jpg", "JPEG")
		Renderer.UseBackPhoto(bmp)
		State.UsePhoto = True
		State.PhotoZoom = 100
		State.PhotoX = 0.5
		State.PhotoY = 0.5
	Catch
		Log(LastException)
		ToastMessageShow(Ui.T("Não foi possível abrir esta foto. Escolha outra.", "This photo could not be opened. Choose another one."), True)
		Return
	End Try
	State.Save
	BuildTools
	DrawPreview
End Sub

Private Sub btnSave_Click
	If Busy Then Return
	Busy = True
	State.Save
	Wait For (Media.SaveToGallery(Renderer.Export(State))) Complete (Saved As Boolean)
	Busy = False
	Dim ph As Phone
	If Saved Then
		ToastMessageShow(Ui.T("Imagem guardada", "Image saved"), False)
	Else If ph.SdkVersion >= 29 Then
		ToastMessageShow(Ui.T("Não foi possível guardar. Verifique o espaço livre.", "Could not save. Check the free space."), True)
	End If
End Sub

Private Sub btnShare_Click
	If Busy Then Return
	Busy = True
	State.Save
	Media.Share(Renderer.Export(State))
	Busy = False
End Sub

Private Sub btnAbout_Click
	B4XPages.ShowPage("about")
End Sub

Public Sub EditAvatar
	B4XPages.ShowPage("avatar")
	PageAvatar.PickPhoto
End Sub
#End Region

Private Sub NewLabel(EventName As String, Text As String, Size As Float, Color As Int, Bold As Boolean) As B4XView
	Dim lbl As Label
	lbl.Initialize(EventName)
	Dim x As B4XView = lbl
	If Bold Then
		x.Font = xui.CreateDefaultBoldFont(Size)
	Else
		x.Font = xui.CreateDefaultFont(Size)
	End If
	x.TextColor = Color
	x.Text = Text
	Return x
End Sub

Private Sub NewIcon(EventName As String, Code As Int, Size As Float, Color As Int) As B4XView
	Dim lbl As Label
	lbl.Initialize(EventName)
	Dim x As B4XView = lbl
	x.Font = xui.CreateMaterialIcons(Size)
	x.TextColor = Color
	x.Text = Chr(Code)
	x.SetTextAlignment("CENTER", "CENTER")
	Return x
End Sub
