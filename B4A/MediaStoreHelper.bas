B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Loads pictures chosen by the user, saves the result to the gallery and shares it. No storage permission needed.
Sub Class_Globals
	Private xui As XUI
	Private Provider As FileProvider
	Private ion As Object
End Sub

Public Sub Initialize
	Provider.Initialize
	'images shared in earlier sessions are no longer needed
	For Each f As String In File.ListFiles(Provider.SharedFolder)
		File.Delete(Provider.SharedFolder, f)
	Next
End Sub

'Loads a picture no larger than MaxSize and turns it upright when the camera saved it rotated.
Public Sub LoadPicture(Dir As String, FileName As String, MaxSize As Int) As B4XBitmap
	Dim bmp As B4XBitmap = xui.LoadBitmapResize(Dir, FileName, MaxSize, MaxSize, True)
	Dim degrees As Int = 0
	Try
		Dim ins As InputStream = File.OpenInput(Dir, FileName)
		Dim jo As JavaObject = Me
		degrees = jo.RunMethod("exifDegrees", Array(ins))
		ins.Close
	Catch
		Log(LastException)
	End Try
	If degrees <> 0 Then bmp = bmp.Rotate(degrees)
	Return bmp
End Sub

Public Sub WriteImage(Bmp As B4XBitmap, Dir As String, FileName As String, ImageFormat As String)
	Dim out As OutputStream = File.OpenOutput(Dir, FileName, False)
	If ImageFormat = "JPEG" Then
		Bmp.WriteToStream(out, 96, "JPEG")
	Else
		Bmp.WriteToStream(out, 100, "PNG")
	End If
	out.Close
End Sub

Public Sub Share(Bmp As B4XBitmap, ImageFormat As String)
	Dim name As String = NewFileName(ImageFormat)
	WriteImage(Bmp, Provider.SharedFolder, name, ImageFormat)
	Dim in1 As Intent
	in1.Initialize(in1.ACTION_SEND, "")
	in1.SetType(MimeOf(ImageFormat))
	in1.PutExtra("android.intent.extra.STREAM", Provider.GetFileUri(name))
	in1.Flags = 1 'FLAG_GRANT_READ_URI_PERMISSION
	StartActivity(in1)
End Sub

'Android 10+: straight to Pictures/Quotey. Older versions: the user picks the folder.
'Returns the address of the saved image, or an empty text.
Public Sub SaveToGallery(Bmp As B4XBitmap, ImageFormat As String) As ResumableSub
	Dim name As String = NewFileName(ImageFormat)
	WriteImage(Bmp, File.DirInternalCache, name, ImageFormat)
	Dim address As String = ""
	If UsesPicker Then
		Wait For (SaveWithPicker(name, MimeOf(ImageFormat))) Complete (Picked As String)
		address = Picked
	Else
		Dim jo As JavaObject = Me
		address = jo.RunMethod("insertImage", Array(File.Combine(File.DirInternalCache, name), name, MimeOf(ImageFormat)))
	End If
	File.Delete(File.DirInternalCache, name)
	Return address
End Sub

Public Sub UsesPicker As Boolean
	Dim ph As Phone
	Return ph.SdkVersion < 29
End Sub

'Opens a saved image in the gallery. False when no app can show it.
Public Sub OpenImage(Address As String) As Boolean
	Try
		Dim in1 As Intent
		in1.Initialize(in1.ACTION_VIEW, Address)
		in1.Flags = 1 'FLAG_GRANT_READ_URI_PERMISSION
		StartActivity(in1)
		Return True
	Catch
		Log(LastException)
		Return False
	End Try
End Sub

Private Sub SaveWithPicker(FileName As String, Mime As String) As ResumableSub
	Dim in1 As Intent
	in1.Initialize("android.intent.action.CREATE_DOCUMENT", "")
	in1.AddCategory("android.intent.category.OPENABLE")
	in1.PutExtra("android.intent.extra.TITLE", FileName)
	in1.SetType(Mime)
	Dim me1 As JavaObject = Me
	Dim ba1 As JavaObject = me1.RunMethod("getBA", Null)
	ion = ba1.CreateEvent("anywheresoftware.b4a.IOnActivityResult", "ion", Null)
	ba1.RunMethod("startActivityForResult", Array(ion, in1))
	Wait For ion_Event (MethodName As String, Args() As Object)
	If -1 = Args(0) Then 'RESULT_OK
		Dim result As JavaObject = Args(1)
		Dim place As JavaObject = result.RunMethod("getData", Null)
		Dim ctxt As JavaObject
		ctxt.InitializeContext
		Dim out As OutputStream = ctxt.RunMethodJO("getContentResolver", Null).RunMethod("openOutputStream", Array(place))
		File.Copy2(File.OpenInput(File.DirInternalCache, FileName), out)
		out.Close
		Dim address As String = place.RunMethod("toString", Null)
		Return address
	End If
	Return ""
End Sub

Private Sub NewFileName(ImageFormat As String) As String
	Dim extension As String = ".png"
	If ImageFormat = "JPEG" Then extension = ".jpg"
	Return "quotey_" & DateTime.Now & extension
End Sub

Private Sub MimeOf(ImageFormat As String) As String
	If ImageFormat = "JPEG" Then Return "image/jpeg"
	Return "image/png"
End Sub

#If JAVA
public int exifDegrees(java.io.InputStream in) throws Exception {
	int o = new android.media.ExifInterface(in).getAttributeInt(android.media.ExifInterface.TAG_ORIENTATION, 1);
	if (o == 6) return 90;
	if (o == 3) return 180;
	if (o == 8) return 270;
	return 0;
}

public String insertImage(String path, String name, String mime) {
	android.content.ContentResolver cr = anywheresoftware.b4a.BA.applicationContext.getContentResolver();
	android.net.Uri uri = null;
	try {
		android.content.ContentValues cv = new android.content.ContentValues();
		cv.put("_display_name", name);
		cv.put("mime_type", mime);
		cv.put("relative_path", "Pictures/Quotey");
		cv.put("is_pending", 1);
		uri = cr.insert(android.provider.MediaStore.Images.Media.EXTERNAL_CONTENT_URI, cv);
		if (uri == null) return "";
		java.io.InputStream in = new java.io.FileInputStream(path);
		java.io.OutputStream out = cr.openOutputStream(uri);
		byte[] buf = new byte[65536];
		int n;
		while ((n = in.read(buf)) > 0) out.write(buf, 0, n);
		out.close();
		in.close();
		cv.clear();
		cv.put("is_pending", 0);
		cr.update(uri, cv, null, null);
		return uri.toString();
	} catch (Exception e) {
		e.printStackTrace();
		if (uri != null) cr.delete(uri, null, null);
		return "";
	}
}
#End If
