B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'Option lists and colour helpers for the posts. The colours of the app itself are in Theme.
Sub Process_Globals
	Public Const GRADIENT_COUNT As Int = 12
End Sub

Public Sub HighlightColors As Int()
	Return Array As Int(0xFFFF7A45, 0xFFFFD43B, 0xFF4ADE80, 0xFF38BDF8, 0xFFF472B6, 0xFFA78BFA, 0xFFEF4444, 0xFFFFFFFF, 0xFF14171C)
End Sub

'The first one is the blue used by Facebook. Files/badges.png has the badge in these colours, in the same order.
Public Sub BadgeColors As Int()
	Return Array As Int(0xFF1877F2, 0xFFDE3A1F, 0xFF16A34A, 0xFFE0A100, 0xFF7C3AED, 0xFFDB2777, 0xFF0F766E, 0xFF6B7280, 0xFF111827)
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
