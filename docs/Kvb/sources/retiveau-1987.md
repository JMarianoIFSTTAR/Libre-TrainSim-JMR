# Roger Retiveau — « La signalisation ferroviaire » (source extract)

> **Source:** Roger RETIVEAU, *La signalisation ferroviaire*, October 1987
> (hectographed type-set edition scanned as PDF) —
> https://lafibre.info/images/doc/198710_la_signalisation_ferroviaire_roger_retiveau.pdf
> (fetched 2026-12-26, PDF converted to text, 22 191 lines).
>
> A reference technical book on French railway signalling, published **before**
> KVB entered service (end of 1990). It documents the **state of the network
> KVB was designed to improve**: signal repetition by *crocodile* and by
> **balise** (the intermittent transmission principle KVB generalises), the
> pre-announcement signalling for 160–220 km/h lines, and the 27 MHz induction
> operating principle. The extract below is the balise-repetition chapter,
> quoted verbatim.

## 1. Signal repetition by balise (chapter excerpt, § « Répétition par balise »)

> Les sections de ligne munies de la signalisation de préannonce (voir chapitre
> 8) sont équipées de la répétition des signaux par balise en plus de la
> répétition par crocodile.
>
> La répétition des signaux par balise fonctionne sans contact, par effet
> d'induction entre la balise du signal répété et un capteur de l'engin moteur.
> La balise est installée dans la partie gauche de la voie.

**Signals repeated by balise:**

> • tous les signaux normalement répétés par crocodile,
> • les signaux de préannonce (feu vert clignotant et tableau «P»).
>
> A l'exception des tableaux «P», qui comportent une balise mais pas de
> crocodile, chaque signal ou groupe de signaux répété comporte une balise en
> plus du crocodile.

**On-board interface and switching:**

> Chaque engin moteur intéressé comporte, en plus de la brosse, deux capteurs
> dont un seul est en service (capteur gauche dans le sens de la marche).
>
> La commutation sur l'engin moteur de la répétition par crocodile à la
> répétition par balise s'opère automatiquement au franchissement du premier
> signal, équipé d'une balise, répété «ouvert». Dès que cette commutation est
> réalisée, un voyant «B», à lettre noire sur fond blanc, s'allume en
> permanence sur le pupitre de conduite.
>
> […] lorsque l'engin moteur rentre sur une section de ligne équipée de la
> seule répétition par crocodile, la commutation inverse s'opère au passage
> d'une balise spéciale, dite «balise de fin de zone», et le voyant «B»
> s'éteint.

**Driver announcements at pre-announcement signals:**

> 1. au franchissement d'un signal normalement répété par crocodile: par les
>    indications sonores habituelles de «signal ouvert» ou «signal fermé»,
> 2. au franchissement d'un signal de préannonce:
>    — tableau «P» mobile ouvert, par l'indication sonore «signal ouvert»,
>    — feu vert clignotant ou tableau «P» fermé, par l'indication sonore
>      «signal fermé» modulée, accompagnée de l'allumage d'un voyant
>      clignotant «P», à lettre noire sur fond vert.
>
> L'arrêt de l'indication sonore modulée ne peut être obtenu, par appui sur le
> bouton de vigilance, qu'après un délai d'environ 3 secondes. L'allumage du
> voyant «P» persiste environ 12 secondes.

## 2. Why this matters for KVB

* The 27 MHz induction balise in the 1987 book is the **same physical
  principle** KVB uses at scale (balise energised by the passing train — see
  the Godard extract, § 3.1.3). The « balise de fin de zone » concept
  prefigures the KVB fixed/switchable balise field.
* The pre-announcement signalling (feu vert clignotant / tableau « P ») on
  160–220 km/h sections is exactly what the KVB 1st stage replaced
  (**1 000 pre-announcement signals**, substituting CSEE balises with KVB
  balises — see the CGPC extract and the Godard extract § 3.2); the CGPC
  report again confirms this substitution.
* The book does **not** describe KVB itself (it predates its commissioning) —
  it is used here only as the documented pre-KVB baseline of French signal
  repetition.
