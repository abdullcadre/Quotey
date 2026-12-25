B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.7
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private Const SITE As String = "https://abdullcadre.github.io/"
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.Color = Ui.BG
	Dim w As Int = Root.Width - 48dip
	Dim back As B4XView = NewLabel("btnBack", Chr(0xE5C4), 24, Ui.FG)
	back.Font = xui.CreateMaterialIcons(24)
	back.SetTextAlignment("CENTER", "CENTER")
	Root.AddView(back, 4dip, 4dip, 48dip, 48dip)
	Dim title As B4XView = NewLabel("", "Quotey", 32, Ui.FG)
	title.Font = xui.CreateDefaultBoldFont(32)
	Root.AddView(title, 24dip, 72dip, w, 48dip)
	Root.AddView(NewLabel("", Ui.T("Versão ", "Version ") & Application.VersionName, 14, Ui.MUTED), 24dip, 120dip, w, 28dip)
	Dim info As B4XView = NewLabel("", Ui.T("Transforme frases em imagens prontas a partilhar. As suas fotos e textos ficam no telemóvel.", "Turn your words into images ready to share. Your photos and texts stay on your phone."), 16, Ui.FG)
	info.SetTextAlignment("TOP", "LEFT")
	Root.AddView(info, 24dip, 164dip, w, 100dip)
	Root.AddView(NewLabel("", Ui.T("Criado por Abdul Cadre", "Made by Abdul Cadre"), 14, Ui.MUTED), 24dip, 272dip, w, 28dip)
	Dim btnSite As B4XView = NewLabel("btnSite", "abdullcadre.github.io", 15, Ui.ACCENT)
	Root.AddView(btnSite, 24dip, 300dip, w, 48dip)
End Sub

Private Sub btnSite_Click
	Dim p As PhoneIntents
	StartActivity(p.OpenBrowser(SITE))
End Sub

Private Sub btnBack_Click
	B4XPages.ClosePage(Me)
End Sub

Private Sub NewLabel(EventName As String, Text As String, Size As Float, Color As Int) As B4XView
	Dim lbl As Label
	lbl.Initialize(EventName)
	Dim x As B4XView = lbl
	x.Font = xui.CreateDefaultFont(Size)
	x.TextColor = Color
	x.Text = Text
	x.SetTextAlignment("CENTER", "LEFT")
	Return x
End Sub
