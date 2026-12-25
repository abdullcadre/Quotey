B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=13.7
@EndOfDesignText@
'Palette, option lists and language helper shared by every page.
Sub Process_Globals
	Public Const BG As Int = 0xFF0F1420
	Public Const SURFACE As Int = 0xFF1A2130
	Public Const SURFACE_HIGH As Int = 0xFF283145
	Public Const FG As Int = 0xFFF4F1EC
	Public Const MUTED As Int = 0xFF98A2B5
	Public Const ACCENT As Int = 0xFFFF7A45
	Public Const ON_ACCENT As Int = 0xFF20110A
	Public Const GRADIENT_COUNT As Int = 12
	Private mLang As String
End Sub

'Portuguese on devices set to Portuguese, English everywhere else.
Public Sub T(Pt As String, En As String) As String
	If mLang = "" Then
		Dim jo As JavaObject
		jo.InitializeStatic("java.util.Locale")
		mLang = jo.RunMethodJO("getDefault", Null).RunMethod("getLanguage", Null)
	End If
	If mLang = "pt" Then Return Pt
	Return En
End Sub

Public Sub CardColors As Int()
	Return Array As Int(0xFF17212D, 0xFF000000, 0xFFFFFFFF, 0xFFFFF4E0, 0xFF3B1F2B, 0xFF123B3A, 0xFF1E3A8A, 0xFFB3261E, 0xFFFFC857, 0xFFCDE7D8)
End Sub

Public Sub GradientColors(Index As Int) As Int()
	Select Index
		Case 0
			Return Array As Int(0xFF2B2D5B, 0xFFE4572E, 0xFFFFC15E)
		Case 1
			Return Array As Int(0xFF0B3C49, 0xFF16A085)
		Case 2
			Return Array As Int(0xFF0F2027, 0xFF2C5364)
		Case 3
			Return Array As Int(0xFFFF5F6D, 0xFFFFC371)
		Case 4
			Return Array As Int(0xFF134E5E, 0xFF71B280)
		Case 5
			Return Array As Int(0xFF42275A, 0xFFB5577D)
		Case 6
			Return Array As Int(0xFF1D4ED8, 0xFF38BDF8)
		Case 7
			Return Array As Int(0xFFF6D8AE, 0xFFE9A178)
		Case 8
			Return Array As Int(0xFFE8ECF1, 0xFFBCC8D8)
		Case 9
			Return Array As Int(0xFF111111, 0xFF3A3A3A)
		Case 10
			Return Array As Int(0xFF7A1F1F, 0xFFD9480F)
		Case Else
			Return Array As Int(0xFFFFD43B, 0xFFFFA94D)
	End Select
End Sub

'Export size in pixels: width, height.
Public Sub FormatSize(Index As Int) As Int()
	Select Index
		Case 1
			Return Array As Int(1080, 1350)
		Case 2
			Return Array As Int(1080, 1920)
		Case 3
			Return Array As Int(1920, 1080)
		Case Else
			Return Array As Int(1080, 1080)
	End Select
End Sub

Public Sub WithAlpha(Color As Int, Alpha As Int) As Int
	Return Bit.Or(Bit.And(Color, 0x00FFFFFF), Bit.ShiftLeft(Alpha, 24))
End Sub

'Perceived brightness, 0 (black) to 255 (white).
Public Sub Luminance(Color As Int) As Int
	Dim cr As Int = Bit.And(Bit.UnsignedShiftRight(Color, 16), 0xFF)
	Dim cg As Int = Bit.And(Bit.UnsignedShiftRight(Color, 8), 0xFF)
	Dim cb As Int = Bit.And(Color, 0xFF)
	Return (cr * 299 + cg * 587 + cb * 114) / 1000
End Sub
