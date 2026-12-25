B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Settings: language, theme and what to do after saving.
Sub Class_Globals
	Private Root As B4XView
	Private Main1 As B4XMainPage
	Private Kit As UIKit
	Private Content As B4XView
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Main1 = B4XPages.MainPage
	Kit = Main1.Kit
End Sub

Private Sub B4XPage_Appear
	Build
End Sub

Private Sub Build
	Kit.SetRoot(Root)
	Kit.PaintBars
	Dim act As Activity = B4XPages.GetNativeParent(Me)
	act.Color = Theme.SideBack
	Dim host As B4XView = Kit.CreatePage(Me, Lang.T("Settings"))
	Content = Kit.AddScroll(host, 520dip)

	Dim languages As List
	languages.Initialize
	languages.Add(Array As String("pt", "Português", Theme.IC_LANGUAGE))
	languages.Add(Array As String("en", "English", Theme.IC_LANGUAGE))
	AddCard(16dip, Lang.T("Language"), Lang.T("Language of the app. Your posts do not change."), "Set_Language", languages, Lang.Code)

	Dim themes As List
	themes.Initialize
	themes.Add(Array As String("light", Lang.T("Light"), Theme.IC_SUN))
	themes.Add(Array As String("dark", Lang.T("Dark"), Theme.IC_MOON))
	Dim current As String = "light"
	If Theme.Dark Then current = "dark"
	AddCard(172dip, Lang.T("Theme"), Lang.T("Colours of the app."), "Set_Theme", themes, current)

	Dim after As List
	after.Initialize
	after.Add(Array As String("ask", Lang.T("Ask"), "-1"))
	after.Add(Array As String("open", Lang.T("Open"), "-1"))
	after.Add(Array As String("nothing", Lang.T("Do nothing"), "-1"))
	AddCard(328dip, Lang.T("After saving"), Lang.T("What to do with the image that was just saved."), "Set_After", after, Prefs.GetValue("after_save", "ask"))
End Sub

Private Sub AddCard (Top As Int, Title As String, Text As String, Action As String, Items As List, Selected As String)
	Dim w As Int = Root.Width - 32dip
	Dim c As B4XView = Kit.CreateCard(Theme.Surface, Theme.Line, 14dip)
	Content.AddView(c, 16dip, Top, w, 140dip)
	c.AddView(Kit.CreateLabel(Title, 16, Theme.TextMain, True, "CENTER", "LEFT"), 20dip, 12dip, w - 40dip, 26dip)
	c.AddView(Kit.CreateLabel(Text, 13, Theme.TextMuted, False, "TOP", "LEFT"), 20dip, 41dip, w - 40dip, 36dip)
	Kit.AddSegments(c, Me, Action, Items, Selected, 20dip, 80dip, w - 40dip, 46dip)
End Sub

Private Sub Set_Language (Value As Object)
	Prefs.PutValue("language", Value)
	Prefs.Load
	Build
End Sub

Private Sub Set_Theme (Value As Object)
	Prefs.PutValue("theme", Value)
	Prefs.Load
	Build
End Sub

Private Sub Set_After (Value As Object)
	Prefs.PutValue("after_save", Value)
	Build
End Sub

Private Sub Go_Back (Value As Object)
	B4XPages.ClosePage(Me)
End Sub
