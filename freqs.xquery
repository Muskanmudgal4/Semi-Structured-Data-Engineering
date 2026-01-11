let $docs := collection("./cw1files?select=*.xml")
let $pairs := 
  for $doc in $docs
  let $words := $doc//w
  for $i in 1 to count($words) - 1
  let $target := normalize-space(lower-case($words[$i]))
  let $successor := normalize-space(lower-case($words[$i + 1]))
  return <pair>
           <target>{$target}</target>
           <successor>{$successor}</successor>
         </pair>

let $results :=
  for $pair in $pairs
  group by $t := data($pair/target), $s := data($pair/successor)
  where $t = "has"
  let $freq := count($pair)
  order by $freq descending
  return 
    <tr>
      <td>{ $t }</td>
      <td>{ $s }</td>
      <td>{ $freq }</td>
    </tr>

return
  <table border="1" cellpadding="5" cellspacing="0">
    <thead>
      <tr>
        <th><i>Target</i></th>
        <th><i>Successor</i></th>
        <th><i>Frequency</i></th>
      </tr>
    </thead>
    <tbody>{ $results }</tbody>
  </table>