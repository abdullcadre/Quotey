B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Words of the post: message or code, name, username and profile picture.
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private Main1 As B4XMainPage
	Private Kit As UIKit
	Private ime1 As IME
	Private Host As B4XView
	Private Fields As B4XView
	Private txtMessage, txtTitle, txtName, txtHandle As EditText
	Private lblCount As B4XView
	Private Loading As Boolean
	Private IsCode As Boolean
	Private Remembered As Boolean
	Private Const MAX_CHARS As Int = 600
	Private Const MAX_CODE As Int = 3000
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Main1 = B4XPages.MainPage
	Kit = Main1.Kit
	ime1.Initialize("")
End Sub

Private Sub B4XPage_Appear
	Remembered = False
	Build
End Sub

Private Sub Build
	Loading = True
	Kit.SetRoot(Root)
	IsCode = (Main1.State.PostStyle = Main1.State.STYLE_CODE)
	Dim title As String = Lang.T("Text")
	If IsCode Then title = Lang.T("Code")
	Host = Kit.CreatePage(Me, title)
	Root.AddView(Kit.CreateButton(Me, "Go_Back", "", Lang.T("Done"), -1, "primary", 100dip, 40dip), Root.Width - 112dip, 8dip, 100dip, 40dip)
	Fields = Kit.AddScroll(Host, 640dip)
	Dim w As Int = Root.Width - 32dip
	Dim y As Int = 12dip

	lblCount = Kit.CreateLabel("", 13, Theme.TextMuted, False, "CENTER", "RIGHT")
	Fields.AddView(lblCount, Root.Width - 136dip, y, 116dip, 26dip)
	If IsCode Then
		AddCaption(y, CodeText)
		Dim boxHeight As Int = 230dip
		txtMessage.Initialize("txtMessage")
		txtMessage.SingleLine = False
		StyleField(txtMessage, Lang.T("Paste or type the code"))
		txtMessage.Typeface = Typeface.MONOSPACE
		txtMessage.TextSize = 14
		txtMessage.Gravity = Bit.Or(Gravity.TOP, Gravity.LEFT)
		txtMessage.InputType = 0x000A0001 'text, several lines, no suggestions
		Fields.AddView(txtMessage, 16dip, y + 30dip, w, boxHeight)
		y = y + 30dip + boxHeight + 12dip
		AddCaption(y, Lang.T("File name"))
		txtTitle.Initialize("txtTitle")
		txtTitle.SingleLine = True
		StyleField(txtTitle, "Main.bas")
		txtTitle.InputType = 0x00080001 'no suggestions
		Fields.AddView(txtTitle, 16dip, y + 30dip, w, 52dip)
		y = y + 94dip
	Else
		AddCaption(y, Lang.T("Message"))
		txtMessage.Initialize("txtMessage")
		txtMessage.SingleLine = False
		StyleField(txtMessage, Lang.T("Write your text"))
		txtMessage.Gravity = Bit.Or(Gravity.TOP, Gravity.LEFT)
		txtMessage.InputType = 0x00024001 'text, several lines, capital at the start of a sentence
		Fields.AddView(txtMessage, 16dip, y + 30dip, w, 140dip)
		y = y + 180dip
		Fields.AddView(Kit.CreateButton(Me, "Highlight_Text", "", Lang.T("Highlight"), Theme.IC_HIGHLIGHT, "soft", 132dip, 44dip), 16dip, y, 132dip, 44dip)
		Fields.AddView(Kit.CreateLabel(Lang.T("Select the words first, or write *like this*."), 13, Theme.TextMuted, False, "CENTER", "LEFT"), 160dip, y, w - 146dip, 44dip)
		y = y + 58dip
		AddCaption(y, Lang.T("Name"))
		txtName.Initialize("txtName")
		txtName.SingleLine = True
		StyleField(txtName, Lang.T("Your name"))
		Fields.AddView(txtName, 16dip, y + 30dip, w, 52dip)
		y = y + 94dip
	End If

	AddCaption(y, Lang.T("Username"))
	txtHandle.Initialize("txtHandle")
	txtHandle.SingleLine = True
	StyleField(txtHandle, "@")
	txtHandle.InputType = 0x00080001 'no suggestions
	Fields.AddView(txtHandle, 16dip, y + 30dip, w, 52dip)
	y = y + 98dip

	If Main1.State.PostStyle = Main1.State.STYLE_POST Then
		AddAvatar(y)
		y = y + 88dip
	End If

	If IsCode Then
		txtMessage.Text = Main1.State.CodeText
		txtTitle.Text = Main1.State.CodeTitle
	Else
		txtMessage.Text = Main1.State.Message
		txtName.Text = Main1.State.DisplayName
	End If
	txtHandle.Text = Main1.State.Handle
	Loading = False
	ShowCount
End Sub

Private Sub CodeText As String
	Dim names() As String = CodeColors.Languages
	Return Lang.T("Code") & " (" & names(Main1.State.CodeLanguage) & ")"
End Sub

Private Sub AddCaption (Top As Int, Text As String)
	Fields.AddView(Kit.CreateLabel(Text, 13, Theme.TextMuted, False, "CENTER", "LEFT"), 20dip, Top, 220dip, 26dip)
End Sub

Private Sub AddAvatar (Top As Int)
	Dim has As Boolean = Main1.Renderer.HasAvatar
	If has Then
		Fields.AddView(Kit.ShowBitmap(Main1.Renderer.AvatarPicture.Resize(72dip, 72dip, True)), 16dip, Top, 72dip, 72dip)
	Else
		Dim empty As B4XView = Kit.CreateCard(Theme.SurfaceSoft, Theme.Line, 36dip)
		Fields.AddView(empty, 16dip, Top, 72dip, 72dip)
		empty.AddView(Kit.CreateIcon(Theme.IC_USER, Theme.ROW_GREY, 32dip), 20dip, 20dip, 32dip, 32dip)
	End If
	Fields.AddView(Kit.CreateButton(Me, "Choose_Avatar", "", Lang.T("Profile picture"), -1, "soft", 136dip, 44dip), 104dip, Top + 14dip, 136dip, 44dip)
	If has Then Fields.AddView(Kit.CreateIconButton(Me, "Remove_Avatar", "", Theme.IC_TRASH, Theme.ROW_GREY, Lang.T("Remove picture"), 48dip), 248dip, Top + 12dip, 48dip, 48dip)
End Sub

'The page gets shorter when the keyboard opens; the fields can still be scrolled.
Private Sub B4XPage_Resize (Width As Int, Height As Int)
	If Host.IsInitialized = False Then Return
	Dim h As Int = Max(1dip, Height - Kit.TITLE_HEIGHT)
	Host.Height = h
	If Host.NumberOfViews > 0 Then Host.GetView(0).Height = h
End Sub

Private Sub B4XPage_Background
	Main1.State.Save
End Sub

Private Sub B4XPage_Disappear
	ime1.HideKeyboard
	Main1.State.Save
End Sub

Private Sub ShowCount
	If IsCode Then
		lblCount.Text = Main1.State.CodeText.Length & "/" & MAX_CODE
	Else
		lblCount.Text = Main1.State.Message.Length & "/" & MAX_CHARS
	End If
End Sub

'One step of undo for each visit to this page.
Private Sub BeforeChange
	If Remembered Then Return
	Remembered = True
	Main1.Remember("text" & DateTime.Now)
End Sub

Private Sub txtMessage_TextChanged (Old As String, New As String)
	If Loading Then Return
	BeforeChange
	Dim limit As Int = MAX_CHARS
	If IsCode Then limit = MAX_CODE
	lblCount.TextColor = Theme.TextMuted
	If New.Length > limit Then lblCount.TextColor = Theme.Accent
	Dim kept As String = New.SubString2(0, Min(limit, New.Length))
	If IsCode Then Main1.State.CodeText = kept Else Main1.State.Message = kept
	ShowCount
End Sub

Private Sub txtTitle_TextChanged (Old As String, New As String)
	If Loading Then Return
	BeforeChange
	Main1.State.CodeTitle = New.Trim
End Sub

Private Sub txtName_TextChanged (Old As String, New As String)
	If Loading Then Return
	BeforeChange
	Main1.State.DisplayName = New.Trim
End Sub

Private Sub txtHandle_TextChanged (Old As String, New As String)
	If Loading Then Return
	BeforeChange
	Dim h As String = New.Trim.Replace(" ", "").Replace("@", "")
	If h <> "" Then h = "@" & h
	Main1.State.Handle = h
End Sub

'Highlights the selected words or, without a selection, the word where the cursor is.
Private Sub Highlight_Text (Value As Object)
	Dim old As String = txtMessage.Text
	Dim first As Int = txtMessage.SelectionStart
	Dim changedText As String = Markup.ToggleSelection(old, first, txtMessage.SelectionLength)
	If changedText = old Then
		Kit.ShowToast(Lang.T("Select one or more words first."))
		Return
	End If
	txtMessage.Text = changedText
	txtMessage.SelectionStart = Min(changedText.Length, Max(0, first + changedText.Length - old.Length))
End Sub

Private Sub Go_Back (Value As Object)
	B4XPages.ClosePage(Me)
End Sub

Private Sub Choose_Avatar (Value As Object)
	Main1.EditAvatar
End Sub

Private Sub Remove_Avatar (Value As Object)
	File.Delete(File.DirInternal, "avatar.jpg")
	Main1.Renderer.RemoveAvatar
	Build
End Sub

Private Sub StyleField (txt As EditText, Hint As String)
	Dim cd As ColorDrawable
	cd.Initialize2(Theme.Surface, 10dip, 1dip, Theme.Line)
	txt.Background = cd
	txt.Padding = Array As Int(14dip, 12dip, 14dip, 12dip)
	txt.TextColor = Theme.TextMain
	txt.TextSize = 16
	txt.Hint = Hint
	txt.HintColor = Theme.TextMuted
End Sub
