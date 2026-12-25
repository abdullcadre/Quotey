B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Crops the profile picture: drag to move, slider to zoom.
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private Main1 As B4XMainPage
	Private Kit As UIKit
	Private Chooser As ContentChooser
	Private Box As B4XView
	Private cvs As B4XCanvas
	Private sb As SeekBar
	Private Src As B4XBitmap
	Private HasSrc As Boolean
	Private Zoom As Float = 1
	Private PosX As Float = 0.5
	Private PosY As Float = 0.5
	Private TouchX, TouchY, StartX, StartY As Float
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
	Kit.SetRoot(Root)
	Dim host As B4XView = Kit.CreatePage(Me, Lang.T("Profile picture"))
	Dim w As Int = Root.Width
	Root.AddView(Kit.CreateButton(Me, "Use_Picture", "", Lang.T("Use"), -1, "primary", 92dip, 40dip), w - 104dip, 8dip, 92dip, 40dip)
	Dim side As Int = Min(w - 32dip, host.Height - 160dip)
	Box = xui.CreatePanel("box")
	host.AddView(Box, (w - side) / 2, 16dip, side, side)
	cvs.Initialize(Box)
	host.AddView(Kit.CreateLabel(Lang.T("Zoom"), 13, Theme.TextMuted, False, "CENTER", "LEFT"), 24dip, side + 28dip, 60dip, 48dip)
	sb.Initialize("zoom")
	sb.Max = 200
	sb.Value = (Zoom - 1) * 100
	host.AddView(sb, 80dip, side + 28dip, w - 104dip, 48dip)
	host.AddView(Kit.CreateButton(Me, "Choose_Other", "", Lang.T("Choose another photo"), Theme.IC_IMAGE, "soft", 216dip, 44dip), (w - 216dip) / 2, side + 88dip, 216dip, 44dip)
	Redraw
End Sub

Public Sub PickPhoto
	HasSrc = False
	Zoom = 1
	Chooser.Initialize("chooser")
	Chooser.Show("image/*", Lang.T("Choose a profile picture"))
End Sub

Private Sub chooser_Result (Success As Boolean, Dir As String, FileName As String)
	If Success = False Then
		If HasSrc = False Then B4XPages.ClosePage(Me)
		Return
	End If
	Try
		Src = Main1.Media.LoadPicture(Dir, FileName, 1200)
		HasSrc = True
	Catch
		Log(LastException)
		Kit.ShowToast(Lang.T("This photo could not be opened. Choose another one."))
		Return
	End Try
	Zoom = 1
	PosX = 0.5
	PosY = 0.5
	If sb.IsInitialized Then sb.Value = 0
	Redraw
End Sub

Private Sub zoom_ValueChanged (Value As Int, UserChanged As Boolean)
	If UserChanged = False Then Return
	Zoom = 1 + Value / 100
	Redraw
End Sub

Private Sub box_Touch (Action As Int, X As Float, Y As Float)
	If HasSrc = False Then Return
	If Action = Box.TOUCH_ACTION_DOWN Then
		TouchX = X
		TouchY = Y
		StartX = PosX
		StartY = PosY
	Else If Action = Box.TOUCH_ACTION_MOVE Then
		Dim fit As Float = Box.Width / CropSide
		Dim extraX As Float = Src.Width * fit - Box.Width
		Dim extraY As Float = Src.Height * fit - Box.Height
		If extraX > 1 Then PosX = Max(0, Min(1, StartX - (X - TouchX) / extraX))
		If extraY > 1 Then PosY = Max(0, Min(1, StartY - (Y - TouchY) / extraY))
		Redraw
	End If
End Sub

'Side of the visible square, in source pixels.
Private Sub CropSide As Int
	Return Max(1, Floor(Min(Src.Width, Src.Height) / Zoom))
End Sub

Private Sub Cropped(Side As Int) As B4XBitmap
	Dim c As Int = CropSide
	Dim cut As B4XBitmap = Src.Crop(Floor((Src.Width - c) * PosX), Floor((Src.Height - c) * PosY), c, c)
	Return cut.Resize(Side, Side, False)
End Sub

Private Sub Redraw
	If Box.IsInitialized = False Then Return
	Dim side As Float = Box.Width
	cvs.DrawRect(cvs.TargetRect, Theme.SurfaceSoft, True, 0)
	If HasSrc Then
		cvs.DrawBitmap(Cropped(Box.Width), cvs.TargetRect)
		'a very thick ring darkens everything outside the circle
		cvs.DrawCircle(side / 2, side / 2, side, 0xA00F1420, False, side)
		cvs.DrawCircle(side / 2, side / 2, side / 2 - 1dip, 0xFFFFFFFF, False, 2dip)
	End If
	cvs.Invalidate
End Sub

Private Sub Use_Picture (Value As Object)
	If HasSrc = False Then Return
	Dim bmp As B4XBitmap = Cropped(512)
	Main1.Media.WriteImage(bmp, File.DirInternal, "avatar.jpg", "JPEG")
	Main1.Renderer.UseAvatar(bmp)
	B4XPages.ClosePage(Me)
End Sub

Private Sub Choose_Other (Value As Object)
	Chooser.Initialize("chooser")
	Chooser.Show("image/*", Lang.T("Choose a profile picture"))
End Sub

Private Sub Go_Back (Value As Object)
	B4XPages.ClosePage(Me)
End Sub
