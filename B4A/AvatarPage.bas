B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.7
@EndOfDesignText@
'Crops the profile picture: drag to move, slider to zoom.
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private Main1 As B4XMainPage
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
	Root.Color = Ui.BG
	Main1 = B4XPages.MainPage
	Dim w As Int = Root.Width
	Root.AddView(NewLabel("btnBack", Ui.T("Cancelar", "Cancel"), 15, Ui.FG), 8dip, 4dip, 100dip, 48dip)
	Dim btnUse As B4XView = NewLabel("btnUse", Ui.T("Usar", "Use"), 15, Ui.ON_ACCENT)
	btnUse.SetColorAndBorder(Ui.ACCENT, 0, 0, 20dip)
	Root.AddView(btnUse, w - 96dip, 8dip, 80dip, 40dip)
	Dim side As Int = Min(w - 32dip, Root.Height - 220dip)
	Box = xui.CreatePanel("box")
	Root.AddView(Box, (w - side) / 2, 72dip, side, side)
	cvs.Initialize(Box)
	sb.Initialize("zoom")
	sb.Max = 200
	Root.AddView(sb, 24dip, 72dip + side + 16dip, w - 48dip, 48dip)
	Dim btnOther As B4XView = NewLabel("btnOther", Ui.T("Escolher outra foto", "Choose another photo"), 14, Ui.FG)
	btnOther.SetColorAndBorder(Ui.SURFACE_HIGH, 0, 0, 20dip)
	Root.AddView(btnOther, (w - 200dip) / 2, 72dip + side + 76dip, 200dip, 40dip)
	Redraw
End Sub

Public Sub PickPhoto
	HasSrc = False
	Redraw
	Chooser.Initialize("chooser")
	Chooser.Show("image/*", Ui.T("Escolher foto de perfil", "Choose a profile picture"))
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
		ToastMessageShow(Ui.T("Não foi possível abrir esta foto. Escolha outra.", "This photo could not be opened. Choose another one."), True)
		Return
	End Try
	Zoom = 1
	PosX = 0.5
	PosY = 0.5
	sb.Value = 0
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
	cvs.DrawRect(cvs.TargetRect, Ui.SURFACE, True, 0)
	If HasSrc Then
		cvs.DrawBitmap(Cropped(Box.Width), cvs.TargetRect)
		'a very thick ring darkens everything outside the circle
		cvs.DrawCircle(side / 2, side / 2, side, 0xA00F1420, False, side)
		cvs.DrawCircle(side / 2, side / 2, side / 2 - 1dip, 0xFFFFFFFF, False, 2dip)
	End If
	cvs.Invalidate
End Sub

Private Sub btnUse_Click
	If HasSrc = False Then Return
	Dim bmp As B4XBitmap = Cropped(512)
	Main1.Media.WriteImage(bmp, File.DirInternal, "avatar.jpg", "JPEG")
	Main1.Renderer.UseAvatar(bmp)
	B4XPages.ClosePage(Me)
End Sub

Private Sub btnOther_Click
	Chooser.Initialize("chooser")
	Chooser.Show("image/*", Ui.T("Escolher foto de perfil", "Choose a profile picture"))
End Sub

Private Sub btnBack_Click
	B4XPages.ClosePage(Me)
End Sub

Private Sub NewLabel(EventName As String, Text As String, Size As Float, Color As Int) As B4XView
	Dim lbl As Label
	lbl.Initialize(EventName)
	Dim x As B4XView = lbl
	x.Font = xui.CreateDefaultBoldFont(Size)
	x.TextColor = Color
	x.Text = Text
	x.SetTextAlignment("CENTER", "CENTER")
	Return x
End Sub
