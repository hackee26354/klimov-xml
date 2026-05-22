<?xml version="1.0" encoding="utf-8"?>
<xsl:stylesheet version="1.0"
                xmlns:xsl="http://www.w3.org/1999/XSL/Transform">

    <xsl:output method="html" encoding="utf-8" indent="yes"/>

    <!-- Ключ для группировки по уникальным городам -->
    <xsl:key name="city-key" match="item" use="@city"/>

    <!-- Ключ для группировки компаний внутри конкретного города -->
    <xsl:key name="org-key" match="item" use="concat(@city, '|', @org)"/>

    <!-- Ключ для группировки уникальных товаров внутри конкретной компании конкретного города -->
    <xsl:key name="product-key" match="item" use="concat(@city, '|', @org, '|', @title)"/>

    <xsl:template match="/">
        <html>
            <head>
                <meta http-equiv="Content-Type" content="text/html; charset=UTF-8"/>
                <title>Города</title>
            </head>
            <body>
                <h1>Города и компании</h1>

                <ul>
                    <!-- Первая группировка: города -->
                    <xsl:for-each select="orgs/item[generate-id() = generate-id(key('city-key', @city)[1])]">
                        <xsl:variable name="city" select="@city"/>

                        <li>
                            <h3>
                                <xsl:value-of select="$city"/>
                            </h3>

                            <p>
                                <xsl:text>Всего товаров: </xsl:text>
                                <xsl:value-of select="count(key('city-key', $city))"/>
                            </p>

                            <!-- Вторая группировка: компании внутри города -->
                            <xsl:for-each select="key('city-key', $city)[generate-id() = generate-id(key('org-key', concat($city, '|', @org))[1])]">
                                <xsl:variable name="org" select="@org"/>

                                <ul>
                                    <li>
                                        <h4>
                                            <xsl:value-of select="$org"/>
                                        </h4>

                                        <p>
                                            <xsl:text>Всего товаров: </xsl:text>
                                            <xsl:value-of select="count(key('org-key', concat($city, '|', $org)))"/>
                                        </p>

                                        <ul>
                                            <xsl:for-each select="key('org-key', concat($city, '|', $org))[generate-id() = generate-id(key('product-key', concat($city, '|', $org, '|', @title))[1])]">
                                                <xsl:sort select="@title"/>
                                                <li>
                                                    <xsl:value-of select="@title"/>
                                                </li>
                                            </xsl:for-each>
                                        </ul>
                                    </li>
                                </ul>
                            </xsl:for-each>
                        </li>
                    </xsl:for-each>
                </ul>
            </body>
        </html>
    </xsl:template>
</xsl:stylesheet>
