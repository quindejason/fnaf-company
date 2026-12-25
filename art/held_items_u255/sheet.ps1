Add-Type -AssemblyName System.Drawing
function Sheet($names,$cols,$out,$w=640,$h=498){ $rows=[math]::Ceiling($names.Count/$cols); $b=New-Object System.Drawing.Bitmap ($w*$cols),($h*$rows); $g=[System.Drawing.Graphics]::FromImage($b); $g.Clear([System.Drawing.Color]::FromArgb(98,101,114)); $g.InterpolationMode='HighQualityBicubic'; $i=0; foreach($n in $names){ $im=[System.Drawing.Image]::FromFile("$PWD\preview_$n.png"); $g.DrawImage($im,($i%$cols)*$w,[math]::Floor($i/$cols)*$h,$w,$h); $im.Dispose(); $i++ }; $b.Save($out); $g.Dispose(); $b.Dispose() }

