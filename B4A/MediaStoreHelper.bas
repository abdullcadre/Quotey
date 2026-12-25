B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=13.7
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
		Bmp.WriteToStream(out, 92, "JPEG")
	Else
		Bmp.WriteToStream(out, 100, "PNG")
	End If
	out.Close
End Sub

Public Sub Share(Bmp As B4XBitmap)
	Dim name As String = NewFileName
	WriteImage(Bmp, Provider.SharedFolder, name, "PNG")
	Dim in1 As Intent
	in1.Initialize(in1.ACTION_SEND, "")
	in1.SetType("image/png")
	in1.PutExtra("android.intent.extra.STREAM", Provider.GetFileUri(name))
	in1.Flags = 1 'FLAG_GRANT_READ_URI_PERMISSION
	StartActivity(in1)
End Sub

'Android 10+: straight to Pictures/Quotey. Older versions: the user picks the folder.
Public Sub SaveToGallery(Bmp As B4XBitmap) As ResumableSub
	Dim name As String = NewFileName
	WriteImage(Bmp, File.DirInternalCache, name, "PNG")
	Dim ok As Boolean = False
	Dim ph As Phone
	If ph.SdkVersion >= 29 Then
		Dim jo As JavaObject = Me
		ok = jo.RunMethod("insertImage", Array(File.Combine(File.DirInternalCache, name), name))
	Else
		Wait For (SaveWithPicker(name)) Complete (Picked As Boolean)
		ok = Picked
	End If
	File.Delete(File.DirInternalCache, name)
	Return ok
End Sub

Private Sub SaveWithPicker(FileName As String) As ResumableSub
	Dim in1 As Intent
	in1.Initialize("android.intent.action.CREATE_DOCUMENT", "")
	in1.AddCategory("android.intent.category.OPENABLE")
	in1.PutExtra("android.intent.extra.TITLE", FileName)
	in1.SetType("image/png")
	Dim me1 As JavaObject = Me
	Dim ba1 As JavaObject = me1.RunMethod("getBA", Null)
	ion = ba1.CreateEvent("anywheresoftware.b4a.IOnActivityResult", "ion", Null)
	ba1.RunMethod("startActivityForResult", Array(ion, in1))
	Wait For ion_Event (MethodName As String, Args() As Object)
	If -1 = Args(0) Then 'RESULT_OK
		Dim result As JavaObject = Args(1)
		Dim ctxt As JavaObject
		ctxt.InitializeContext
		Dim out As OutputStream = ctxt.RunMethodJO("getContentResolver", Null).RunMethod("openOutputStream", Array(result.RunMethod("getData", Null)))
		File.Copy2(File.OpenInput(File.DirInternalCache, FileName), out)
		out.Close
		Return True
	End If
	Return False
End Sub

Private Sub NewFileName As String
	Return "quotey_" & DateTime.Now & ".png"
End Sub

#If JAVA
public int exifDegrees(java.io.InputStream in) throws Exception {
	int o = new android.media.ExifInterface(in).getAttributeInt(android.media.ExifInterface.TAG_ORIENTATION, 1);
	if (o == 6) return 90;
	if (o == 3) return 180;
	if (o == 8) return 270;
	return 0;
}

public boolean insertImage(String path, String name) {
	android.content.ContentResolver cr = anywheresoftware.b4a.BA.applicationContext.getContentResolver();
	android.net.Uri uri = null;
	try {
		android.content.ContentValues cv = new android.content.ContentValues();
		cv.put("_display_name", name);
		cv.put("mime_type", "image/png");
		cv.put("relative_path", "Pictures/Quotey");
		cv.put("is_pending", 1);
		uri = cr.insert(android.provider.MediaStore.Images.Media.EXTERNAL_CONTENT_URI, cv);
		if (uri == null) return false;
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
		return true;
	} catch (Exception e) {
		e.printStackTrace();
		if (uri != null) cr.delete(uri, null, null);
		return false;
	}
}
#End If
