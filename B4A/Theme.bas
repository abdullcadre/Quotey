B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'Colours, icon positions and links. The palette is the one of LoteDoc.
Sub Process_Globals
	Public Const APP_VERSION As String = "2.1.1"

	'Set by Apply; different in the light and dark themes
	Public Dark As Boolean
	Public Background As Int
	Public SideBack As Int
	Public Surface As Int
	Public SurfaceSoft As Int
	Public SurfaceHover As Int
	Public Line As Int
	Public TextMain As Int
	Public TextMuted As Int
	Public Accent As Int
	Public AccentSoft As Int
	Public AccentSoftHover As Int
	Public RowText As Int
	Public RowAccent As Int

	'The same in both themes
	Public Const PRIMARY As Int = 0xFFDE3A1F
	Public Const PRIMARY_HOVER As Int = 0xFFC73119
	Public Const WHITE As Int = 0xFFFFFFFF
	Public Const SHADE As Int = 0x73101418
	Public Const CLEAR As Int = 0x00FFFFFF
	Public Const TOAST As Int = 0xFF2A2D33

	'Column of each icon in icons.png (96 x 96 each), from Lucide
	Public Const IC_MENU As Int = 0
	Public Const IC_UNDO As Int = 1
	Public Const IC_REDO As Int = 2
	Public Const IC_SHARE As Int = 3
	Public Const IC_SAVE As Int = 4
	Public Const IC_TEXT As Int = 5
	Public Const IC_STYLE As Int = 6
	Public Const IC_HIGHLIGHT As Int = 7
	Public Const IC_CARD As Int = 8
	Public Const IC_IMAGE As Int = 9
	Public Const IC_FORMAT As Int = 10
	Public Const IC_SHUFFLE As Int = 11
	Public Const IC_SETTINGS As Int = 12
	Public Const IC_ABOUT As Int = 13
	Public Const IC_PLUS As Int = 14
	Public Const IC_POSTS As Int = 15
	Public Const IC_SUN As Int = 16
	Public Const IC_MOON As Int = 17
	Public Const IC_LANGUAGE As Int = 18
	Public Const IC_EXTERNAL As Int = 19
	Public Const IC_MAIL As Int = 20
	Public Const IC_OK As Int = 21
	Public Const IC_WARNING As Int = 22
	Public Const IC_SQUARE As Int = 23
	Public Const IC_CHECKED As Int = 24
	Public Const IC_BACK As Int = 25
	Public Const IC_ALIGN_LEFT As Int = 26
	Public Const IC_ALIGN_CENTER As Int = 27
	Public Const IC_ALIGN_RIGHT As Int = 28
	Public Const IC_TRASH As Int = 29
	Public Const IC_COPY As Int = 30
	Public Const IC_USER As Int = 31
	Public Const IC_CODE As Int = 32
	Public Const IC_QUOTE As Int = 33
	Public Const IC_CENTER As Int = 34
	Public Const IC_EDIT As Int = 35
	Public Const IC_WEB As Int = 36

	'Row of icons.png: the colour of the icon
	Public Const ROW_DARK As Int = 0
	Public Const ROW_WHITE As Int = 1
	Public Const ROW_RED As Int = 2
	Public Const ROW_SALMON As Int = 3
	Public Const ROW_GREY As Int = 4

	Public Const AUTHOR_NAME As String = "Abdul Cadre"
	Public Const AUTHOR_SITE As String = "https://abdullcadre.github.io/"
	Public Const AUTHOR_LINKEDIN As String = "https://www.linkedin.com/in/abdullcadre"
	Public Const AUTHOR_EMAIL As String = "abdullcadre@gmail.com"
	Public Const SITE_PAGE As String = "https://abdullcadre.github.io/quotey/en/"
	Public Const SITE_PAGE_PT As String = "https://abdullcadre.github.io/quotey/"
	Public Const PRIVACY_PAGE As String = "https://abdullcadre.github.io/quotey/en/privacy.html"
	Public Const PRIVACY_PAGE_PT As String = "https://abdullcadre.github.io/quotey/privacidade.html"
End Sub

Public Sub Apply (UseDark As Boolean)
	Dark = UseDark
	If Dark Then
		Background = 0xFF16191D
		SideBack = 0xFF1D2125
		Surface = 0xFF282D33
		SurfaceSoft = 0xFF333940
		SurfaceHover = 0xFF3E454D
		Line = 0xFF3B4249
		TextMain = 0xFFF5F6F7
		TextMuted = 0xFFB1B8C0
		Accent = 0xFFFF7A45
		AccentSoft = 0xFF42322C
		AccentSoftHover = 0xFF523C33
		RowText = ROW_WHITE
		RowAccent = ROW_SALMON
	Else
		Background = 0xFFF5F5FA
		SideBack = 0xFFFFFFFF
		Surface = 0xFFFFFFFF
		SurfaceSoft = 0xFFF3F3F6
		SurfaceHover = 0xFFE9E9F1
		Line = 0xFFE3E3EC
		TextMain = 0xFF26262B
		TextMuted = 0xFF5F5F6B
		Accent = 0xFFCF3318
		AccentSoft = 0xFFFFE9E4
		AccentSoftHover = 0xFFFFDAD1
		RowText = ROW_DARK
		RowAccent = ROW_RED
	End If
End Sub
