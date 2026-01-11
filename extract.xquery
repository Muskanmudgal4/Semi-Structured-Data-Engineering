let $files := collection("./cw1files/?select=*.xml")
return
  <html>
    <table border = "1">
      <tr>
        <th>Target</th>
        <th>Successor</th>
      </tr>
      {
        for $w in $files//w[lower-case(normalize-space(.)) = "has"]
        let $next := $w/following-sibling::w[1]
        where exists($next)
        return
          <tr>
            <td>{normalize-space($w/text())}</td>
            <td>{normalize-space($next/text())}</td>
          </tr>
      }
    </table>
  </html>