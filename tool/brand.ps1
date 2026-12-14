Add-Type -AssemblyName System.Drawing
foreach ($entry in @(@('icon',1024,1),@('mark',640,1),@('launch',1152,0.8))) {
  $name,$size,$scale=$entry
  $bitmap=[Drawing.Bitmap]::new($size,$size)
  $g=[Drawing.Graphics]::FromImage($bitmap)
  $g.SmoothingMode='AntiAlias'
  if ($name -eq 'icon') {$g.Clear([Drawing.ColorTranslator]::FromHtml('#FCEAF0'))}
  $plum=[Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml('#5E103B'))
  $rose=[Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml('#E2597A'))
  $g.TranslateTransform($size/2,$size/2)
  $s=$size*$scale/1000
  $g.ScaleTransform($s,$s)
  $ring=[Drawing.Drawing2D.GraphicsPath]::new()
  $ring.AddBezier(257,-240,35,-486,-361,-327,-361,10)
  $ring.AddBezier(-361,10,-361,490,351,490,351,10)
  $ring.AddBezier(351,10,351,-90,310,-174,240,-224)
  $ring.AddBezier(240,-224,422,-27,283,299,12,299)
  $ring.AddBezier(12,299,-395,299,-397,-321,39,-321)
  $ring.AddBezier(39,-321,113,-321,194,-294,257,-240)
  $g.FillPath($plum,$ring)
  $g.FillEllipse($rose,254,-338,68,68)
  $petal=[Drawing.Drawing2D.GraphicsPath]::new()
  $petal.AddBezier(0,0,-64,-68,-138,-161,-27,-244)
  $petal.AddLine(-27,-244,0,-208)
  $petal.AddLine(0,-208,27,-244)
  $petal.AddBezier(27,-244,138,-161,64,-68,0,0)
  foreach ($i in 1..5) {$g.FillPath($rose,$petal); $g.RotateTransform(72)}
  $g.FillEllipse($plum,-37,-37,74,74)
  $bitmap.Save("$pwd\assets\brand\$name.png",[Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose()
  $bitmap.Dispose()
}
