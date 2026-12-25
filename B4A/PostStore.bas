B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'My posts: every post that was saved, shared or left for another one. Each has its settings, a small picture and its photo.
Sub Class_Globals
	Private xui As XUI
	Private Folder As String
End Sub

Public Sub Initialize
	If File.Exists(File.DirInternal, "posts") = False Then File.MakeDir(File.DirInternal, "posts")
	Folder = File.Combine(File.DirInternal, "posts")
End Sub

'Newest first.
Public Sub Ids As List
	Dim res As List
	res.Initialize
	For Each name As String In File.ListFiles(Folder)
		If name.EndsWith(".map") Then
			Dim id As Long = name.SubString2(0, name.Length - 4)
			res.Add(id)
		End If
	Next
	res.Sort(False)
	Return res
End Sub

'Keeps the post. A post that came from the list replaces its older version.
Public Sub Store (State As PostState, Picture As B4XBitmap, Media As MediaStoreHelper)
	If State.PostId = 0 Then State.PostId = DateTime.Now
	Dim id As Long = State.PostId
	Media.WriteImage(Picture.Resize(480, 480, True), Folder, id & ".jpg", "JPEG")
	If State.UsePhoto And File.Exists(File.DirInternal, "background.jpg") Then
		File.Copy(File.DirInternal, "background.jpg", Folder, id & "_photo.jpg")
	Else
		File.Delete(Folder, id & "_photo.jpg")
	End If
	File.WriteMap(Folder, id & ".map", State.ToMap)
End Sub

Public Sub Thumbnail (Id As Long) As B4XBitmap
	Return xui.LoadBitmap(Folder, Id & ".jpg")
End Sub

Public Sub HasThumbnail (Id As Long) As Boolean
	Return File.Exists(Folder, Id & ".jpg")
End Sub

'Puts the post in State, and its photo in the place of the current one.
Public Sub Open (Id As Long, State As PostState)
	State.FromMap(File.ReadMap(Folder, Id & ".map"))
	State.PostId = Id
	If File.Exists(Folder, Id & "_photo.jpg") Then
		File.Copy(Folder, Id & "_photo.jpg", File.DirInternal, "background.jpg")
	Else
		State.UsePhoto = False
	End If
End Sub

Public Sub Delete (Id As Long)
	File.Delete(Folder, Id & ".map")
	File.Delete(Folder, Id & ".jpg")
	File.Delete(Folder, Id & "_photo.jpg")
End Sub
