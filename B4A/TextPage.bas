B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.7
@EndOfDesignText@
'Message, name, username and profile picture.
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private Main1 As B4XMainPage
	Private ime1 As IME
	Private sv As ScrollView
	Private txtMessage, txtName, txtHandle As EditText
	Private lblCount As B4XView
	Private AvatarBox As B4XView
	Private btnRemove As B4XView
	Private Loading As Boolean
	Private Const MAX_CHARS As Int = 600
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.Color = Ui.BG
	Main1 = B4XPages.MainPage
	ime1.Initialize("")
	Loading = True
	Dim w As Int = Root.Width
	Root.AddView(NewIcon("btnBack", 0xE5C4, 24, Ui.FG), 4dip, 4dip, 48dip, 48dip)
	Root.AddView(NewLabel("", Ui.T("Texto", "Text"), 20, Ui.FG, True), 60dip, 0, w - 170dip, 56dip)
	Dim btnDone As B4XView = NewLabel("btnBack", Ui.T("Concluir", "Done"), 15, Ui.ON_ACCENT, True)
	btnDone.SetTextAlignment("CENTER", "CENTER")
	btnDone.SetColorAndBorder(Ui.ACCENT, 0, 0, 20dip)
	Root.AddView(btnDone, w - 112dip, 8dip, 96dip, 40dip)

	sv.Initialize(500dip)
	Root.AddView(sv, 0, 56dip, w, Root.Height - 56dip)
	Dim p As B4XView = sv.Panel
	p.Color = Ui.BG
	Dim fieldW As Int = w - 32dip
	p.AddView(NewLabel("", Ui.T("Mensagem", "Message"), 13, Ui.MUTED, False), 20dip, 8dip, 160dip, 28dip)
	lblCount = NewLabel("", "", 13, Ui.MUTED, False)
	lblCount.SetTextAlignment("CENTER", "RIGHT")
	p.AddView(lblCount, w - 120dip, 8dip, 100dip, 28dip)
	txtMessage.Initialize("txtMessage")
	txtMessage.SingleLine = False
	StyleField(txtMessage, Ui.T("Escreva a sua frase", "Write your text"))
	txtMessage.Gravity = Bit.Or(Gravity.TOP, Gravity.LEFT)
	txtMessage.InputType = 0x00024001 'text, several lines, capital at the start of a sentence
	p.AddView(txtMessage, 16dip, 38dip, fieldW, 150dip)

	p.AddView(NewLabel("", Ui.T("Nome", "Name"), 13, Ui.MUTED, False), 20dip, 200dip, fieldW, 28dip)
	txtName.Initialize("txtName")
	txtName.SingleLine = True
	StyleField(txtName, Ui.T("O seu nome", "Your name"))
	p.AddView(txtName, 16dip, 230dip, fieldW, 52dip)

	p.AddView(NewLabel("", Ui.T("Utilizador", "Username"), 13, Ui.MUTED, False), 20dip, 294dip, fieldW, 28dip)
	txtHandle.Initialize("txtHandle")
	txtHandle.SingleLine = True
	StyleField(txtHandle, "@")
	txtHandle.InputType = 0x00080001 'no suggestions
	p.AddView(txtHandle, 16dip, 324dip, fieldW, 52dip)

	AvatarBox = xui.CreatePanel("")
	p.AddView(AvatarBox, 16dip, 396dip, 72dip, 72dip)
	Dim btnAvatar As B4XView = NewLabel("btnAvatar", Ui.T("Foto de perfil", "Profile picture"), 14, Ui.FG, True)
	btnAvatar.SetTextAlignment("CENTER", "CENTER")
	btnAvatar.SetColorAndBorder(Ui.SURFACE_HIGH, 0, 0, 20dip)
	p.AddView(btnAvatar, 104dip, 412dip, 130dip, 40dip)
	btnRemove = NewLabel("btnRemove", Ui.T("Remover", "Remove"), 14, Ui.MUTED, False)
	btnRemove.SetTextAlignment("CENTER", "CENTER")
	p.AddView(btnRemove, 240dip, 408dip, 84dip, 48dip)
	Loading = False
End Sub

Private Sub B4XPage_Appear
	Loading = True
	txtMessage.Text = Main1.State.Message
	txtName.Text = Main1.State.DisplayName
	txtHandle.Text = Main1.State.Handle
	Loading = False
	ShowCount
	ShowAvatar
End Sub

Private Sub B4XPage_Resize (Width As Int, Height As Int)
	If sv.IsInitialized Then sv.Height = Max(1dip, Height - 56dip)
End Sub

Private Sub B4XPage_Background
	Main1.State.Save
End Sub

Private Sub B4XPage_Disappear
	ime1.HideKeyboard
	Main1.State.Save
End Sub

Private Sub ShowAvatar
	AvatarBox.RemoveAllViews
	Dim has As Boolean = Main1.Renderer.HasAvatar
	btnRemove.Visible = has
	If has Then
		Dim iv As ImageView
		iv.Initialize("")
		Dim x As B4XView = iv
		AvatarBox.AddView(x, 0, 0, 72dip, 72dip)
		x.SetBitmap(Main1.Renderer.AvatarPicture.Resize(72dip, 72dip, True))
	Else
		Dim icon As B4XView = NewIcon("", 0xE7FD, 36, Ui.MUTED)
		icon.SetColorAndBorder(Ui.SURFACE_HIGH, 0, 0, 36dip)
		AvatarBox.AddView(icon, 0, 0, 72dip, 72dip)
	End If
End Sub

Private Sub ShowCount
	lblCount.Text = Main1.State.Message.Length & "/" & MAX_CHARS
End Sub

Private Sub txtMessage_TextChanged (Old As String, New As String)
	If Loading Then Return
	If New.Length > MAX_CHARS Then
		Main1.State.Message = New.SubString2(0, MAX_CHARS)
		lblCount.TextColor = Ui.ACCENT
	Else
		Main1.State.Message = New
		lblCount.TextColor = Ui.MUTED
	End If
	ShowCount
End Sub

Private Sub txtName_TextChanged (Old As String, New As String)
	If Loading Then Return
	Main1.State.DisplayName = New.Trim
End Sub

Private Sub txtHandle_TextChanged (Old As String, New As String)
	If Loading Then Return
	Dim h As String = New.Trim.Replace(" ", "").Replace("@", "")
	If h <> "" Then h = "@" & h
	Main1.State.Handle = h
End Sub

Private Sub btnBack_Click
	B4XPages.ClosePage(Me)
End Sub

Private Sub btnAvatar_Click
	Main1.EditAvatar
End Sub

Private Sub btnRemove_Click
	File.Delete(File.DirInternal, "avatar.jpg")
	Main1.Renderer.RemoveAvatar
	ShowAvatar
End Sub

Private Sub StyleField(txt As EditText, Hint As String)
	Dim cd As ColorDrawable
	cd.Initialize(Ui.SURFACE, 14dip)
	txt.Background = cd
	txt.Padding = Array As Int(14dip, 12dip, 14dip, 12dip)
	txt.TextColor = Ui.FG
	txt.TextSize = 16
	txt.Hint = Hint
	txt.HintColor = Ui.MUTED
End Sub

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
	x.SetTextAlignment("CENTER", "LEFT")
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
