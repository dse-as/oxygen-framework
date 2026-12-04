<schema xmlns="http://purl.oclc.org/dsdl/schematron" 
    xmlns:sqf="http://www.schematron-quickfix.com/validator/process" 
    queryBinding="xslt3" 
    xmlns:xsl="http://www.w3.org/1999/XSL/Transform">

    <ns prefix="tei" uri="http://www.tei-c.org/ns/1.0"/>
    <ns prefix="xs" uri="http://www.w3.org/2001/XMLSchema"/>

    <!-- global variables -->
    
    <let name="filename" value="tokenize(document-uri(/), '/')[last()]"/>
    <let name="dir" value="tokenize(document-uri(/), '/')[last() - 1]"/>
    <let name="type" value="$filename => substring-before('_')"/>
    <let name="typePl" value="$type||'s'"/>
    
    <pattern>
        
        <rule context="tei:TEI">
            <let name="pathToFacs" value="document-uri(/) => replace('sources/tei/','sources/facs/') => replace('.xml$','_facs.xml')"/>
            <assert test="doc-available($pathToFacs)">Missing file with facsimile in <value-of select="$pathToFacs"/></assert>
            
            <let name="idRegex" value="'^'||$type||'_\d{4}'"/>
            <assert test="matches($filename,$idRegex||'\.xml$')">The filename does not follow the conventions.</assert>
            <assert test="contains($filename,@xml:id)">@xml:id must correspond to the filename (<xsl:value-of select="$filename"/>)</assert>
            <assert test="matches(@xml:id,$idRegex||'$')">The <name/> element needs '@xml:id' with the prefix '<xsl:value-of select="$type"/>_' followed by exactly 4 digits.</assert>
            
            <!-- root profile: @subtype only on letters (warning while WIP), canonical @xml:base -->
            <report test="@type = 'dseas-letter' and not(@subtype)" role="warning" sqf:fix="subtype-letter subtype-postcard subtype-telegram">A letter should have @subtype (letter, postcard or telegram).</report>
            <report test="@type = 'dseas-smallform' and @subtype">A smallform must not have @subtype.</report>
            <assert test="@xml:base = 'https://annemarie-schwarzenbach.ch/' || @xml:id || '#'">@xml:base must be 'https://annemarie-schwarzenbach.ch/<value-of select="@xml:id"/>#'.</assert>
            
            <let name="pathRegex" value="$typePl||'/'||substring-after(@xml:id,'_') => substring(1,2)||'/'||@xml:id||'.xml'"/>
            <assert test="matches(document-uri(/),$pathRegex)">The file is not saved in the right location (<xsl:value-of select="$pathRegex"/>; current location: <xsl:value-of select="document-uri(/)"/>).</assert>
            <sqf:fix id="subtype-letter">
                <sqf:description><sqf:title>Set @subtype='letter'</sqf:title></sqf:description>
                <sqf:add node-type="attribute" target="subtype" select="'letter'"/>
            </sqf:fix>
            <sqf:fix id="subtype-postcard">
                <sqf:description><sqf:title>Set @subtype='postcard'</sqf:title></sqf:description>
                <sqf:add node-type="attribute" target="subtype" select="'postcard'"/>
            </sqf:fix>
            <sqf:fix id="subtype-telegram">
                <sqf:description><sqf:title>Set @subtype='telegram'</sqf:title></sqf:description>
                <sqf:add node-type="attribute" target="subtype" select="'telegram'"/>
            </sqf:fix>
        </rule>
        
    </pattern>    
    
    <!-- mandatory elements -->
    
    <pattern>
        
        <!-- teiHeader -->
        <rule context="tei:teiHeader">
            <assert test="tei:fileDesc">A &lt;<name/>&gt; element must contain a &lt;fileDesc&gt; element.</assert>
            <assert test="tei:profileDesc">A &lt;<name/>&gt; element must contain a &lt;profileDesc&gt; element.</assert>
        </rule>
        
        <!-- fileDesc -->
        <rule context="tei:fileDesc">
            <assert test="tei:titleStmt">A &lt;<name/>&gt; element must contain a &lt;titleStmt&gt; element.</assert>
            <assert test="tei:publicationStmt">A &lt;<name/>&gt; element must contain a &lt;publicationStmt&gt; element.</assert>
            <assert test="tei:notesStmt">A &lt;<name/>&gt; element must contain an &lt;notesStmt&gt; element.</assert>
            <assert test="tei:sourceDesc">A &lt;<name/>&gt; element must contain a &lt;sourceDesc&gt; element.</assert>
        </rule>
        
        <!-- titleStmt -->
        <rule context="tei:titleStmt">
            <assert test="tei:title">A &lt;<name/>&gt; element must contain a &lt;title&gt; element.</assert>
            <report test="not(tei:title[@type='desc']) and following::tei:bibl[@type='Manuskript' or @type='Typoskript']" role="warning" sqf:fix="addTitleDesc">A smallform of type 'Manuskript' or 'Typoskript' usually contains an additional title (Titel-Zusatz).</report>
            <sqf:fix id="addTitleDesc">
                <sqf:description>
                    <sqf:title>Add title[@type='desc'] to <name/> element.</sqf:title>
                </sqf:description>
                <sqf:add match="." position="last-child"><title xmlns="http://www.tei-c.org/ns/1.0" type="desc"></title></sqf:add>
            </sqf:fix>
        </rule>

        <!-- notesStmt -->
        <rule context="tei:notesStmt">
            <assert test="tei:note[@type='global_comment']">A &lt;<name/>&gt; element must contain a &lt;note&gt; element of type 'global_comment'.</assert>
        </rule>
        
        <!-- sourceDesc -->
        <rule context="tei:sourceDesc">
            <report test="ancestor::tei:TEI/@type='dseas-letter' and not(tei:msDesc)">A &lt;<name/>&gt; element of a letter must contain a &lt;msDesc&gt; element.</report>
            <report test="ancestor::tei:TEI/@type='dseas-smallform' and not(tei:bibl)">A &lt;<name/>&gt; element of a smallform must contain a &lt;bibl&gt; element.</report>
            <report test="descendant::tei:bibl[@type='Manuskript' or @type='Typoskript'] and not(child::tei:msDesc)" sqf:fix="addMsDesc">A smallform of type 'Manuskript' or 'Typoskript' must contain a msDesc element.</report>
            <sqf:fix id="addMsDesc">
                <sqf:description>
                    <sqf:title>Add msDesc to <name/> element.</sqf:title>
                </sqf:description>
                <sqf:add match="." position="first-child"><msDesc xmlns="http://www.tei-c.org/ns/1.0">
                    <msIdentifier>
                        <repository/>
                        <collection/>
                        <idno/>
                    </msIdentifier>
                </msDesc></sqf:add>
            </sqf:fix>
            
            <report test="not(child::tei:listBibl[@type='related'])" sqf:fix="addListBiblRelated">A smallform or letter must contain a listBibl element of type 'related'.</report>
            <sqf:fix id="addListBiblRelated">
                <sqf:description>
                    <sqf:title>Add listBibl[@type='related'] to <name/> element.</sqf:title>
                </sqf:description>
                <sqf:add match="." position="last-child" xml:space="preserve">   <listBibl xmlns="http://www.tei-c.org/ns/1.0" type="related">
               <listBibl type="online">
                  <bibl/>
               </listBibl>
            </listBibl>
         </sqf:add>
            </sqf:fix>
        </rule>
        
        <!-- msDesc -->
        <rule context="tei:msDesc">
            <report test="ancestor::tei:TEI[@type='dseas-smallform'] and not(following::tei:bibl[@type='Manuskript' or @type='Typoskript'])" sqf:fix="deleteMsDesc">A smallform which is not of type 'Manuskript' or 'Typoskript' must not contain a msDesc element.</report>
            <sqf:fix id="deleteMsDesc">
                <sqf:description>
                    <sqf:title>Delete msDesc element.</sqf:title>
                </sqf:description>
                <sqf:delete match="self::*"/>
            </sqf:fix>
        </rule>
        
        <!-- profileDesc -->
        <rule context="tei:profileDesc">
            <assert test="tei:langUsage">A &lt;<name/>&gt; element must contain a &lt;langUsage&gt; element.</assert>
            <assert test="tei:textClass">A &lt;<name/>&gt; element must contain a &lt;textClass&gt; element.</assert>
            <report test="ancestor::tei:TEI/@type='dseas-letter' and not(tei:correspDesc)">A &lt;<name/>&gt; element of a letter must contain a &lt;correspDesc&gt; element.</report>
        </rule>
        
    </pattern>

    <!-- erroneous encoding -->

    <pattern>
        
        <!-- anchor -->
        <rule context="tei:anchor">
            <report test="@xml:id = preceding::tei:anchor/@xml:id or @xml:id = following::tei:anchor/@xml:id" sqf:fix="addXMLID">A &lt;<name/>&gt; element must contain an unique @xml:id attribute.</report>
            <assert test="@xml:id" sqf:fix="addXMLID">A &lt;<name/>&gt; element must contain an @xml:id attribute.</assert>
            <sqf:fix id="addXMLID">
                <sqf:description>
                    <sqf:title>Add @xml:id attribute to <name/> element.</sqf:title>
                </sqf:description>
                <xsl:variable name="id" select="if (ancestor::element()[last()]//*:anchor/@xml:id[replace(.,'a','') castable as xs:integer]) 
                    then max(for $id in ancestor::element()[last()]//*:anchor/@xml:id[replace(.,'a','') castable as xs:integer]/replace(.,'a','') return xs:int($id)) + 1
                    else count(ancestor::element()[last()]//*:anchor)"/>
                <sqf:add target="xml:id" node-type="attribute"><xsl:value-of select="'a'||$id"/></sqf:add>
            </sqf:fix>
        </rule>
        
        <!-- rs -->
        <rule context="tei:rs">
            <report test="@xml:id = preceding::tei:rs/@xml:id or @xml:id = following::tei:rs/@xml:id" sqf:fix="addXMLIDRs">A &lt;<name/>&gt; element must contain an unique @xml:id attribute.</report>
            <assert test="@xml:id" sqf:fix="addXMLIDRs">A &lt;<name/>&gt; element must contain an @xml:id attribute.</assert>
            <sqf:fix id="addXMLIDRs">
                <sqf:description>
                    <sqf:title>Add @xml:id attribute to <name/> element.</sqf:title>
                </sqf:description>
                <xsl:variable name="id" select="if (ancestor::element()[last()]//*:rs/@xml:id[replace(.,'r','') castable as xs:integer]) 
                    then max(for $id in ancestor::element()[last()]//*:rs/@xml:id[replace(.,'r','') castable as xs:integer]/replace(.,'r','') return xs:int($id)) + 1
                    else count(ancestor::element()[last()]//*:rs)"/>
                <sqf:add target="xml:id" node-type="attribute"><xsl:value-of select="'r'||$id"/></sqf:add>
            </sqf:fix>
        </rule>
        
        <!-- hi -->
        <rule context="tei:hi[not(ancestor::tei:titleStmt)]">
            <assert test="@rendition">A &lt;<name/>&gt; element needs to have @rendition attribute.</assert>
        </rule>
        
        <!-- note -->
        <rule context="tei:note[not(@type)][ancestor::tei:text]">
            <report test="not(ancestor::tei:figure) and not(@type)" sqf:fix="addTypeAnnotation">A &lt;<name/>&gt; element in text must contain a @type attribute with the value 'annotation|endnote|figure_note|footnote'.</report>
            <sqf:fix id="addTypeAnnotation">
                <sqf:description>
                    <sqf:title>Add type attribute to <name/> element.</sqf:title>
                </sqf:description>
                <sqf:add target="type" node-type="attribute"></sqf:add>
            </sqf:fix>
            <report test="ancestor::tei:figure and not(@type='figure_note')" sqf:fix="addTypeFigureNote">A &lt;<name/>&gt; element in figure must contain a @type attribute with the value 'figure_note'.</report>
            <sqf:fix id="addTypeFigureNote">
                <sqf:description>
                    <sqf:title>Add type attribute with value 'figure_note' to <name/> element.</sqf:title>
                </sqf:description>
                <sqf:add target="type" node-type="attribute"><xsl:value-of select="'figure_note'"/></sqf:add>
            </sqf:fix>
        </rule>
        
        <!-- note (annotation) -->
        <rule context="tei:note[@type='annotation']">
            <let name="targetEnd" value="@targetEnd => replace('^#','')"/>
            <report test="@targetEnd and not(preceding::tei:anchor[@xml:id=$targetEnd])">A &lt;<name/>&gt; element of type 'annotation' with a @targetEnd attribute must have a preceding &lt;anchor&gt; element with an according @xml:id.</report>
            <report test="@xml:id = preceding::tei:note[@type='annotation']/@xml:id or @xml:id = following::tei:note[@type='annotation']/@xml:id" sqf:fix="addXMLIDAnnotation">A &lt;<name/>&gt; element must contain an unique @xml:id attribute.</report>
            <report test="not(@xml:id)" sqf:fix="addXMLIDAnnotation">A &lt;<name/>&gt; element of type 'annotation' must contain an @xml:id attribute.</report>
            <sqf:fix id="addXMLIDAnnotation">
                <sqf:description>
                    <sqf:title>Add @xml:id attribute to <name/> element.</sqf:title>
                </sqf:description>
                <xsl:variable name="id" select="if (ancestor::element()[last()]//*:note[@type='annotation']/@xml:id[replace(.,'n','') castable as xs:integer]) 
                    then max(for $id in ancestor::element()[last()]//*:note[@type='annotation']/@xml:id[replace(.,'n','') castable as xs:integer]/replace(.,'n','') return xs:int($id)) + 1
                    else count(ancestor::element()[last()]//*:note[@type='annotation'])"/>
                <sqf:add target="xml:id" node-type="attribute"><xsl:value-of select="'n'||$id"/></sqf:add>
            </sqf:fix>
        </rule>
        
        <!-- note (endnote) -->
        <rule context="tei:note[@type='endnote']">
            <let name="xmlId" value="@xml:id"/>
            <report test="@xml:id and not(preceding::tei:ref[@target='#'||$xmlId])">A &lt;<name/>&gt; element of type 'endnote' with an @xml:id must have a preceding &lt;ref&gt; element with an according @target.</report>
            <report test="@xml:id = preceding::tei:note[@type='endnote']/@xml:id or @xml:id = following::tei:note[@type='endnote']/@xml:id" sqf:fix="addXMLIDEndnote">A &lt;<name/>&gt; element must contain an unique @xml:id attribute.</report>
            <report test="not(@xml:id)" sqf:fix="addXMLIDEndnote">A &lt;<name/>&gt; element of type 'endnote' must contain an @xml:id attribute.</report>
            <sqf:fix id="addXMLIDEndnote">
                <sqf:description>
                    <sqf:title>Add @xml:id attribute to <name/> element.</sqf:title>
                </sqf:description>
                <xsl:variable name="id" select="if (ancestor::element()[last()]//*:note[@type='endnote' or @type='footnote']/@xml:id[replace(.,'o','') castable as xs:integer]) 
                    then max(for $id in ancestor::element()[last()]//*:note[@type='endnote' or @type='footnote']/@xml:id[replace(.,'o','') castable as xs:integer]/replace(.,'o','') return xs:int($id)) + 1
                    else count(ancestor::element()[last()]//*:note[@type='endnote' or @type='footnote'])"/>
                <sqf:add target="xml:id" node-type="attribute"><xsl:value-of select="'o'||$id"/></sqf:add>
            </sqf:fix>
        </rule>
        
        <!-- note (footnote) -->
        <rule context="tei:note[@type='footnote']">
            <let name="xmlId" value="@xml:id"/>
            <report test="@xml:id and not(preceding::tei:ref[@target='#'||$xmlId])">A &lt;<name/>&gt; element of type 'footnote' with an @xml:id must have a preceding &lt;ref&gt; element with an according @target.</report>
            <report test="@xml:id = preceding::tei:note[@type='footnote']/@xml:id or @xml:id = following::tei:note[@type='footnote']/@xml:id" sqf:fix="addXMLIDFootnote">A &lt;<name/>&gt; element must contain an unique @xml:id attribute.</report>
            <report test="not(@xml:id)" sqf:fix="addXMLIDFootnote">A &lt;<name/>&gt; element of type 'footnote' must contain an @xml:id attribute.</report>
            <sqf:fix id="addXMLIDFootnote">
                <sqf:description>
                    <sqf:title>Add @xml:id attribute to <name/> element.</sqf:title>
                </sqf:description>
                <xsl:variable name="id" select="if (ancestor::element()[last()]//*:note[@type='endnote' or @type='footnote']/@xml:id[replace(.,'o','') castable as xs:integer]) 
                    then max(for $id in ancestor::element()[last()]//*:note[@type='endnote' or @type='footnote']/@xml:id[replace(.,'o','') castable as xs:integer]/replace(.,'o','') return xs:int($id)) + 1
                    else count(ancestor::element()[last()]//*:note[@type='endnote' or @type='footnote'])"/>
                <sqf:add target="xml:id" node-type="attribute"><xsl:value-of select="'o'||$id"/></sqf:add>
            </sqf:fix>
        </rule>
        
        <!-- note (figure_note) -->
        <rule context="tei:note[@type='figure_note']">
            <report test="not(ancestor::tei:figure)">A &lt;<name/>&gt; element of type 'figure_note' must be a descendant of figure.</report>
        </rule>
        
        <!-- note (global_comment) -->
        <rule context="tei:note[@type='global_comment']">
            <assert test="tei:p">A &lt;<name/>&gt; element of type 'global_comment' must contain a &lt;p&gt; element.</assert>
            <report test="text()[normalize-space()]">A &lt;<name/>&gt; of type 'global_comment' cannot contain text as child node.</report>
            <!-- Übersichtskommentar enthält Text, aber gar keine Zwischentitel-Auszeichnung.
                 Feuert nur, wenn nicht ohnehin schon ein einzelner Absatz unten beanstandet wird. -->
            <report test="normalize-space(string(.)) != ''
                          and not(.//tei:label)
                          and not(tei:p[matches(normalize-space(string(.)), '^[\p{Lu}][^:.!?]{2,40}:')])"
                role="warning">Dieser &lt;<name/>&gt; ist nicht mit &lt;label&gt;-Zwischentiteln (z. B. "Entstehungskontext:", "Historischer Kontext:") strukturiert. Falls der Text Themenabschnitte enthält, sollten diese als &lt;label&gt; ausgezeichnet werden.</report>
        </rule>

        <!-- note (global_comment) > p: erkennbarer Zwischentitel ohne label-Auszeichnung -->
        <rule context="tei:note[@type='global_comment']/tei:p">
            <report test="not(tei:label) and matches(normalize-space(string(.)), '^[\p{Lu}][^:.!?]{2,40}:')"
                role="warning" sqf:fix="wrapSubheadingInLabel">Dieser Absatz beginnt mit einer Zwischenüberschrift (z. B. "Historischer Kontext:"), die als &lt;label&gt; ausgezeichnet werden sollte.</report>
            <sqf:fix id="wrapSubheadingInLabel">
                <sqf:description>
                    <sqf:title>Zwischenüberschrift als &lt;label&gt; auszeichnen</sqf:title>
                </sqf:description>
                <sqf:replace match="text()[normalize-space()][1]">
                    <xsl:analyze-string select="." regex="^(\s*)([\p{{Lu}}][^:.!?]{{2,40}}:)(.*)$" flags="s">
                        <xsl:matching-substring>
                            <xsl:value-of select="regex-group(1)"/>
                            <label xmlns="http://www.tei-c.org/ns/1.0"><xsl:value-of select="regex-group(2)"/></label>
                            <xsl:value-of select="regex-group(3)"/>
                        </xsl:matching-substring>
                        <xsl:non-matching-substring>
                            <xsl:value-of select="."/>
                        </xsl:non-matching-substring>
                    </xsl:analyze-string>
                </sqf:replace>
            </sqf:fix>
        </rule>

        <!-- opener -->
        <rule context="tei:opener">
            <report test="text()[normalize-space()]">An &lt;<name/>&gt; cannot contain text as child node.</report>
        </rule>

        <!-- closer -->
        <rule context="tei:closer">
            <report test="text()[normalize-space()]">A &lt;<name/>&gt; cannot contain text as child node.</report>
        </rule>
        
        <!-- PIs -->
        <rule context="processing-instruction()">
            <assert test="name(.) = 'xml-model'" role="warning">Try to clean up this Oxygen instruction.</assert>
        </rule>

        <!-- persName -->
        <rule context="tei:teiHeader//tei:persName">
            <report test="@key and not(@type)" role="warning">A &lt;<name/>&gt; element must contain a @type attribute.</report>
        </rule>

        <!-- correspAction: evidence type of persons, places and dates -->
        <rule context="tei:TEI[@type='dseas-letter']//tei:correspAction//(tei:persName | tei:placeName | tei:date)/@type">
            <let name="allowedValues" value="'source conjecture'"/>
            <assert test=". = tokenize($allowedValues, ' ')">Unexpected value found in attribute @<name/>. A <name/> attribute may contain only the values <xsl:value-of select="tokenize($allowedValues,' ')[not(position()=last())]" separator=", "/> or <xsl:value-of select="tokenize($allowedValues,' ')[last()]"/>.</assert>
        </rule>

        <rule context="tei:TEI[@type='dseas-smallform']//tei:bibl/tei:persName/@type">
            <let name="allowedValues" value="'author photographer illustrator'"/>
            <assert test=". = tokenize($allowedValues, ' ')">Unexpected value found in attribute @<name/>. A <name/> attribute may contain only the values <xsl:value-of select="tokenize($allowedValues,' ')[not(position()=last())]" separator=", "/> or <xsl:value-of select="tokenize($allowedValues,' ')[last()]"/>.</assert>
        </rule>
        
        <!-- placeName -->
        <rule context="tei:teiHeader//tei:placeName">
            <report test="@key and not(@type)" role="warning">A &lt;<name/>&gt; element must contain a @type attribute.</report>
        </rule>

        <!-- title -->
        <rule context="tei:title">
            <report test="@key and not(@level)" role="warning">A &lt;<name/>&gt; element must contain a @level attribute.</report>
        </rule>

        <!-- listBibl -->
        <rule context="tei:sourceDesc/tei:listBibl">
            <assert test="@type='related'">A &lt;<name/>&gt; element in &lt;sourceDesc&gt; must contain a @type attribute with the value 'related'.</assert>
        </rule>
        
        <rule context="tei:sourceDesc/tei:listBibl/tei:listBibl">
            <let name="allowedAttributeValues" value="'surrogates|editions|translations|online|published|genetic|articleseries|series|witness'"/>
            <assert test="@type and matches(@type,$allowedAttributeValues)">A &lt;<name/>&gt; element in &lt;listBibl&gt; must contain a @type attribute with a valid value (<value-of select="$allowedAttributeValues => replace('\|',', ')"/>).</assert>
        </rule>
        
        <!-- language -->
        <rule context="tei:langUsage/tei:language">
            <let name="ident" value="@ident"/>
            <report test="preceding-sibling::*/@ident = $ident">Duplicate &lt;<name/>&gt; entry.</report>
        </rule>
        
        <!-- keywords -->
        <rule context="tei:keywords/tei:list/tei:item">
            <let name="sameAs" value="@sameAs"/>
            <report test="preceding-sibling::*/@sameAs = $sameAs">Duplicate &lt;<name/>&gt; in keywords.</report>
        </rule>
        
    </pattern>

    <!-- letter correspondents: one correspAction per type, holding one or more persName/orgName -->
    <pattern id="letter-correspondents">

        <rule context="tei:TEI[@type='dseas-letter']//tei:correspAction">
            <let name="keys" value="(tei:persName | tei:orgName)/@key[matches(., '^(person|organisation)_')]"/>
            <assert test="@type = ('sent', 'received')">A &lt;<name/>&gt; must have @type 'sent' or 'received'.</assert>
            <report test="@type = preceding-sibling::tei:correspAction/@type">Only one &lt;<name/>&gt; of type '<value-of select="@type"/>' per letter. Add further persons as additional &lt;persName&gt; inside the existing &lt;<name/>&gt;.</report>
            <assert test="(tei:persName | tei:orgName)[normalize-space()]" role="warning"><value-of select="if (@type = 'sent') then 'Sender' else 'Recipient'"/> is missing (&lt;persName&gt; or &lt;orgName&gt;).</assert>
            <report test="count($keys) ne count(distinct-values($keys))">The same person or organisation is listed more than once (<value-of select="distinct-values(for $k in $keys return $k[count($keys[. = $k]) gt 1])"/>).</report>
            <report test="(tei:persName | tei:orgName)[not(normalize-space(@key))]" role="warning"><value-of select="count((tei:persName | tei:orgName)[not(normalize-space(@key))])"/> &lt;persName&gt;/&lt;orgName&gt; without @key: link to the register or remove empty placeholders.</report>
            <report test="(tei:date | tei:placeName)/following-sibling::*[self::tei:persName or self::tei:orgName]" role="warning">Persons and organisations should come before &lt;date&gt; and &lt;placeName&gt;.</report>
        </rule>

    </pattern>

    <!-- editorial sequence of letters: correspContext/ref[@type='prev'|'next'] with @target = letter ID;
         targets are resolved via the fixed path letters/NN/letter_NNNN.xml -->
    <pattern id="letter-sequence">

        <rule context="tei:correspContext">
            <report test="preceding-sibling::tei:correspContext">Only one &lt;<name/>&gt; per letter.</report>
            <report test="*[not(self::tei:ref)]">A &lt;<name/>&gt; may only contain &lt;ref type="prev|next"&gt;.</report>
        </rule>

        <rule context="tei:correspContext/tei:ref">
            <let name="id" value="string(@target)"/>
            <let name="self" value="string(ancestor::tei:TEI/@xml:id)"/>
            <let name="path" value="resolve-uri('../' || substring($id, 8, 2) || '/' || $id || '.xml', document-uri(/))"/>
            <let name="target" value="if (matches($id, '^letter_\d{4}$') and doc-available($path)) then doc($path) else ()"/>
            <let name="back" value="if (@type = 'next') then 'prev' else 'next'"/>
            <!-- sort keys: earliest known date of this and the target letter -->
            <let name="selfKey" value="string((ancestor::tei:TEI//tei:correspAction[@type='sent']/tei:date/(@when, @notBefore, @notAfter))[1])"/>
            <let name="targetKey" value="string(($target//tei:correspAction[@type='sent']/tei:date/(@when, @notBefore, @notAfter))[1])"/>
            <!-- compared at the common precision, so 1929-07 and 1929-07-15 do not conflict -->
            <let name="n" value="min((string-length($selfKey), string-length($targetKey)))"/>

            <assert test="@type = ('prev', 'next')">A &lt;<name/>&gt; in &lt;correspContext&gt; must have @type 'prev' or 'next'.</assert>
            <assert test="matches($id, '^letter_\d{4}$')">@target must be a letter ID (letter_NNNN).</assert>
            <report test="$id = $self">A letter cannot point to itself.</report>
            <report test="@type = preceding-sibling::tei:ref/@type">Only one '<value-of select="@type"/>' reference per letter.</report>
            <report test="matches($id, '^letter_\d{4}$') and empty($target)" role="warning">Target letter <value-of select="$id"/> not found (<value-of select="$path"/>).</report>
            <report test="exists($target) and $id ne $self and not($target//tei:correspContext/tei:ref[@type = $back][@target = $self])" role="warning">The sequence is not symmetrical: <value-of select="$id"/> has no '<value-of select="$back"/>' reference back to <value-of select="$self"/>.</report>
            <report test="$selfKey and $targetKey and (if (@type = 'prev') then substring($targetKey, 1, $n) gt substring($selfKey, 1, $n) else substring($targetKey, 1, $n) lt substring($selfKey, 1, $n))" role="warning">Date conflict: the <value-of select="if (@type = 'prev') then 'preceding' else 'following'"/> letter <value-of select="$id"/> is dated <value-of select="$targetKey"/>, this letter <value-of select="$selfKey"/>.</report>
        </rule>

        <rule context="tei:ref[@type = ('prev', 'next')]">
            <assert test="parent::tei:correspContext">A &lt;<name/>&gt; of type '<value-of select="@type"/>' belongs in &lt;correspContext&gt;.</assert>
        </rule>

    </pattern>

    <!-- letter and smallform dates: exact (@when) or uncertain range (@notBefore/@notAfter, W3C precision yyyy, yyyy-mm, yyyy-mm-dd) -->
    <pattern id="letter-dates">

        <rule context="tei:TEI[@type='dseas-letter']//tei:correspAction/tei:date | tei:TEI[@type='dseas-smallform']//tei:sourceDesc/tei:bibl/tei:bibl/tei:date">
            <let name="when" value="string(@when)"/>
            <!-- range bounds padded to full dates: earliest day of @notBefore, latest day of @notAfter -->
            <let name="min" value="string(@notBefore) ! (if (matches(., '^\d{4}$')) then . || '-01-01' else if (matches(., '^\d{4}-\d\d$')) then . || '-01' else .)"/>
            <let name="na" value="string(@notAfter)"/>
            <let name="maxBase" value="if (matches($na, '^\d{4}$')) then $na || '-12-31' else if (matches($na, '^\d{4}-\d\d$')) then $na || '-01' else $na"/>
            <let name="max" value="if ($maxBase castable as xs:date and matches($na, '^\d{4}-\d\d$')) then string(xs:date($maxBase) + xs:yearMonthDuration('P1M') - xs:dayTimeDuration('P1D')) else $maxBase"/>
            <!-- legacy workarounds: "1931-05/06", "1928/1929", "1930-12/1931-01" -->
            <let name="slashRange" value="matches($when, '^(\d{4}-\d\d/\d\d|\d{4}(-\d\d)?/\d{4}(-\d\d)?)$')"/>
            <let name="slashMin" value="substring-before($when, '/')"/>
            <let name="slashMax" value="substring-after($when, '/') ! (if (matches(., '^\d\d$')) then substring($when, 1, 5) || . else .)"/>

            <report test="@when and (@notBefore or @notAfter)">A &lt;<name/>&gt; is either exact (@when) or a range (@notBefore/@notAfter), not both.</report>
            <report test="@from or @to" sqf:fix="dateFromToRange">A date uses @notBefore/@notAfter for uncertain dates, not @from/@to (which denote a duration).</report>
            <report test="$min castable as xs:date and $max castable as xs:date and xs:date($min) gt xs:date($max)">@notBefore (<value-of select="@notBefore"/>) must not be later than @notAfter (<value-of select="@notAfter"/>).</report>
            <report test="parent::tei:correspAction and preceding-sibling::tei:date">A &lt;correspAction&gt; may contain only one &lt;<name/>&gt;. Encode alternatives as a range (@notBefore/@notAfter) and explain in a note.</report>
            <report test="parent::tei:correspAction/@type='sent' and not(@when or @notBefore or @notAfter or @from or @to)" role="warning">The date of writing is missing (@when, or @notBefore/@notAfter).</report>
            <report test="$slashRange" sqf:fix="dateSlashRange">Invalid @when '<value-of select="$when"/>': encode uncertain periods as @notBefore/@notAfter.</report>
            <report test="matches($when, '[\[\]]')" sqf:fix="dateBrackets">Invalid @when '<value-of select="$when"/>': remove the brackets and mark the date with @type='conjecture'.</report>

            <sqf:fix id="dateFromToRange">
                <sqf:description><sqf:title>Convert @from/@to to @notBefore/@notAfter</sqf:title></sqf:description>
                <sqf:add use-when="@from" target="notBefore" node-type="attribute" select="string(@from)"/>
                <sqf:add use-when="@to" target="notAfter" node-type="attribute" select="string(@to)"/>
                <sqf:delete match="@from | @to"/>
            </sqf:fix>
            <sqf:fix id="dateSlashRange">
                <sqf:description><sqf:title>Convert '<value-of select="$when"/>' to @notBefore='<value-of select="$slashMin"/>' @notAfter='<value-of select="$slashMax"/>'</sqf:title></sqf:description>
                <sqf:add target="notBefore" node-type="attribute" select="$slashMin"/>
                <sqf:add target="notAfter" node-type="attribute" select="$slashMax"/>
                <sqf:delete match="@when"/>
            </sqf:fix>
            <sqf:fix id="dateBrackets">
                <sqf:description><sqf:title>Remove brackets and set @type='conjecture'</sqf:title></sqf:description>
                <sqf:replace match="@when" target="when" node-type="attribute" select="replace(., '[\[\]]', '')"/>
                <sqf:add target="type" node-type="attribute" select="'conjecture'"/>
            </sqf:fix>
        </rule>

    </pattern>

    <pattern>

        <!-- characters -->
        <rule context="tei:text//text()[not(ancestor::tei:note)]">
            <report test="contains(., '¬')" role="warning">Ungewöhnliches Vorkommen von Negationszeichen "¬". Möglicherweise eine unverarbeitete Silbentrennung?</report>
            <report test="contains(., '[')" role="warning">Ungewöhnliches Vorkommen von eckiger Klammer "[". Möglicherweise ein unverarbeiteter Kommentar?</report>
            <report test="contains(., ']')" role="warning">Ungewöhnliches Vorkommen von eckiger Klammer "]". Möglicherweise ein unverarbeiteter Kommentar?</report>
        </rule>

    </pattern>

    <!-- gemination: <g ref="#ngem|#mgem"> holds exactly the single letter n|m (the mark doubles it) -->
    <pattern id="gemination">

        <rule context="tei:g[@ref = ('#ngem', '#mgem')]">
            <let name="char" value="substring(@ref, 2, 1)"/>
            <assert test=". = $char" sqf:fix="g-ref g-content">&lt;g ref="<value-of select="@ref"/>"&gt; must contain exactly '<value-of select="$char"/>' (found '<value-of select="."/>').</assert>

            <!-- content is the other letter: the @ref is wrong -->
            <sqf:fix id="g-ref" use-when=". = ('n', 'm') and . != substring(@ref, 2, 1)">
                <sqf:description><sqf:title>Set @ref to '#<value-of select="."/>gem'</sqf:title></sqf:description>
                <sqf:add node-type="attribute" target="ref" select="'#' || . || 'gem'"/>
            </sqf:fix>
            <sqf:fix id="g-content">
                <sqf:description><sqf:title>Set content to '<value-of select="substring(@ref, 2, 1)"/>'</sqf:title></sqf:description>
                <sqf:delete match="node()"/>
                <sqf:add position="last-child" select="substring(@ref, 2, 1)"/>
            </sqf:fix>
        </rule>

    </pattern>

    <!-- In DSE-AS an <lb/> marks the START of a line and must be the first content inside the
         block whose line it begins. It is misplaced when it sits in a parent immediately before a
         block-level element (it should be moved into that block), or when it begins a line that has
         no content. Zero-width markers (anchor, pb, milestone, space, cb) are transparent. -->
    <pattern id="lb-placement">

        <rule context="tei:lb">
            <let name="lb" value="."/>
            <let name="probe" value="following-sibling::node()[
                  (self::text() and normalize-space(.) != '')
                  or (self::* and not(self::tei:anchor or self::tei:pb or self::tei:milestone
                       or self::tei:space or self::tei:cb))][1]"/>

            <report role="warning" sqf:fix="moveLbIntoBlock"
                test="$probe[self::tei:div or self::tei:p or self::tei:ab or self::tei:opener
                    or self::tei:closer or self::tei:salute or self::tei:signed or self::tei:dateline
                    or self::tei:byline or self::tei:postscript or self::tei:epigraph
                    or self::tei:argument or self::tei:trailer or self::tei:lg or self::tei:l
                    or self::tei:list or self::tei:item or self::tei:head or self::tei:address
                    or self::tei:addrLine or self::tei:figure or self::tei:table or self::tei:row
                    or self::tei:cell]">[LB-PLACE] In the DSE-AS line-beginning model an &lt;lb/&gt;
                marks the START of a line and must be the first content inside the block it begins.
                This &lt;lb/&gt; is placed before the block element &lt;<value-of
                    select="local-name($probe)"/>&gt;; move it to be the first child of that
                &lt;<value-of select="local-name($probe)"/>&gt;.</report>

            <sqf:fix id="moveLbIntoBlock">
                <sqf:description>
                    <sqf:title>Move this &lt;lb/&gt; to the start of the following block element</sqf:title>
                </sqf:description>
                <sqf:add match="$probe" position="first-child">
                    <xsl:copy-of select="$lb"/>
                </sqf:add>
                <sqf:delete/>
            </sqf:fix>

            <report role="warning"
                test="not($probe) and (parent::tei:p or parent::tei:salute or parent::tei:signed
                    or parent::tei:dateline or parent::tei:byline or parent::tei:addrLine
                    or parent::tei:head or parent::tei:l or parent::tei:div or parent::tei:opener
                    or parent::tei:closer or parent::tei:address or parent::tei:postscript
                    or parent::tei:ab or parent::tei:lg or parent::tei:list or parent::tei:item)"
                >[LB-EMPTY] This &lt;lb/&gt; begins a line that has no content before the end of
                &lt;<value-of select="local-name(parent::*)"/>&gt;. Remove it or move it to the start
                of the next line's content.</report>
        </rule>

    </pattern>

</schema>
