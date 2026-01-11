let $docs := collection("./cw1files?select=*.xml")

(: Single-pass: compute pair frequencies grouped by target and successor :)
let $pairFrequencies := 
  for $doc in $docs
  let $words := $doc//w
  for $i in 1 to count($words) - 1
  let $target := normalize-space(lower-case($words[$i]))
  let $successor := normalize-space(lower-case($words[$i + 1]))
  group by $t := $target, $s := $successor
  return 
    <pairFreq>
      <target>{ $t }</target>
      <successor>{ $s }</successor>
      <count>{ count($i) }</count>
    </pairFreq>

(: Compute target totals from the pair frequencies :)
let $targetTotals :=
  for $pairFreq in $pairFrequencies
  group by $t := data($pairFreq/target)
  return
    <targetTotal>
      <target>{ $t }</target>
      <total>{ sum($pairFreq/count) }</total>
    </targetTotal>

(: Calculate probabilities and output - ONLY for target = "has" :)
let $results :=
  for $pairFreq in $pairFrequencies
  let $target := data($pairFreq/target)
  where $target = "has"
  let $successor := data($pairFreq/successor)
  let $freq := data($pairFreq/count)
  let $total := $targetTotals[target = $target]/total
  let $probability := $freq div $total
  order by $probability descending
  return 
    <entry>
      <target>{ $target }</target>
      <successor>{ $successor }</successor>
      <probability>{ format-number($probability, '0.00') }</probability>
    </entry>

(: Limit to top 20 results :)
let $top20 := subsequence($results, 1, 20)

return
  <html>
    <head>
      <style>
        table {{
          border-collapse: collapse;
          margin: 20px;
          font-family: Arial, sans-serif;
        }}
        th, td {{
          border: 1px solid black;
          padding: 10px;
          text-align: center;
        }}
        th {{
          background-color: #f0f0f0;
          font-style: italic;
        }}
      </style>
    </head>
    <body>
      <table>
        <tr>
          <th>Target</th>
          <th>Successor</th>
          <th>Probability</th>
        </tr>
        {
          for $entry in $top20
          return
            <tr>
              <td>{ data($entry/target) }</td>
              <td>{ data($entry/successor) }</td>
              <td>{ data($entry/probability) }</td>
            </tr>
        }
      </table>
    </body>
  </html>