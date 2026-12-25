B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'My posts: opens or deletes the posts kept in the app.
Sub Class_Globals
	Private Root As B4XView
	Private Main1 As B4XMainPage
	Private Kit As UIKit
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

Private Sub B4XPage_CloseRequest As ResumableSub
	If Kit.CloseDialog Then Return False
	Return True
End Sub

Private Sub Build
	Kit.SetRoot(Root)
	Dim host As B4XView = Kit.CreatePage(Me, Lang.T("My posts"))
	Dim ids As List = Main1.Posts.Ids
	If ids.Size = 0 Then
		ShowEmpty(host)
		Return
	End If
	Dim gap As Int = 12dip
	Dim margin As Int = 16dip
	Dim side As Int = (Root.Width - 2 * margin - gap) / 2
	Dim cardH As Int = side + 48dip
	Dim rows As Int = Ceil(ids.Size / 2)
	Dim content As B4XView = Kit.AddScroll(host, 2 * margin + rows * (cardH + gap))
	DateTime.DateFormat = "dd/MM/yyyy"
	For i = 0 To ids.Size - 1
		Dim id As Long = ids.Get(i)
		Dim c As B4XView = Kit.CreateClickable(Me, "Open_Post", id, Theme.Surface, Theme.SurfaceHover, Theme.Line, 14dip)
		content.AddView(c, margin + (i Mod 2) * (side + gap), margin + Floor(i / 2) * (cardH + gap), side, cardH)
		If Main1.Posts.HasThumbnail(id) Then
			Dim pic As B4XBitmap = Main1.Posts.Thumbnail(id)
			Dim area As Int = side - 16dip
			Dim fit As Float = Min(area / pic.Width, area / pic.Height)
			Dim pw As Int = pic.Width * fit
			Dim ph As Int = pic.Height * fit
			c.AddView(Kit.ShowBitmap(pic), (side - pw) / 2, 8dip + (area - ph) / 2, pw, ph)
		End If
		c.AddView(Kit.CreateLabel(DateTime.Date(id), 13, Theme.TextMuted, False, "CENTER", "LEFT"), 12dip, side, side - 64dip, 44dip)
		c.AddView(Kit.CreateIconButton(Me, "Ask_Delete", id, Theme.IC_TRASH, Theme.ROW_GREY, Lang.T("Delete"), 44dip), side - 48dip, side, 44dip, 44dip)
	Next
End Sub

Private Sub ShowEmpty (Host As B4XView)
	Dim top As Int = Max(24dip, Host.Height / 2 - 170dip)
	Dim tile As B4XView = Kit.CreateCard(Theme.PRIMARY, Theme.PRIMARY, 16dip)
	Host.AddView(tile, (Root.Width - 64dip) / 2, top, 64dip, 64dip)
	tile.AddView(Kit.CreateIcon(Theme.IC_POSTS, Theme.ROW_WHITE, 30dip), 17dip, 17dip, 30dip, 30dip)
	Host.AddView(Kit.CreateLabel(Lang.T("No posts yet"), 17, Theme.TextMain, True, "CENTER", "CENTER"), 24dip, top + 80dip, Root.Width - 48dip, 30dip)
	Host.AddView(Kit.CreateLabel(Lang.T("The posts you save or share stay here, so you can change them later."), 14, Theme.TextMuted, False, "TOP", "CENTER"), 40dip, top + 114dip, Root.Width - 80dip, 48dip)
	Host.AddView(Kit.CreateButton(Me, "Go_Back", "", Lang.T("Back to the editor"), -1, "primary", 200dip, 46dip), (Root.Width - 200dip) / 2, top + 176dip, 200dip, 46dip)
End Sub

Private Sub Open_Post (Id As Object)
	Main1.OpenPost(Id)
	B4XPages.ClosePage(Me)
End Sub

Private Sub Ask_Delete (Id As Object)
	Kit.Ask(Theme.IC_WARNING, Lang.T("Delete this post?"), Lang.T("The images already saved in the gallery stay there."), Lang.T("Delete"), Lang.T("Cancel"), "", Me, "Delete_Answer", Id)
End Sub

Private Sub Delete_Answer (Choice As Object)
	Dim m As Map = Choice
	If m.Get("yes") = False Then Return
	Dim id As Long = m.Get("value")
	Main1.Posts.Delete(id)
	Main1.ForgetPost(id)
	Build
End Sub

Private Sub Go_Back (Value As Object)
	B4XPages.ClosePage(Me)
End Sub
