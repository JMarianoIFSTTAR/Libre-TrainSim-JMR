# Marc Godard — « Le KVB » (source extract)

> **Source:** *LE KVB*, technical page by Marc Godard (retired SNCF engineer),
> hosted on his personal site marc.godard.pagesperso-orange.fr and archived by
> the Wayback Machine —
> http://web.archive.org/web/20160111041020/http://marc.godard.pagesperso-orange.fr/kvb/kvb.htm
> (fetched 2026-12-26).
>
> This is the most precise **public** description of the KVB found to date. The
> page is an engineer's synthesis (with diagrams of the balises, antenna,
> on-board computer and visualization panels); quoting also mentions a special
> issue of the *Revue Générale des Chemins de Fer* dedicated to KVB. Figures and
> rates below are quoted verbatim from the page text layer.

## 1. Historical context (1.1, 2.1)

> Dans les années 70-80, le transport ferroviaire a connu une série
> d'accidents ou catastrophes qui rappela que la sécurité, dans ce domaine,
> quoique d'un niveau élevé n'était pas absolue.
> […] la conviction des experts qu'il sera impossible d'améliorer
> sensiblement cette situation uniquement par des moyens de formation, conduit
> la SNCF à envisager d'adjoindre aux mécaniciens un système de contrôle de
> vitesse. L'objectif d'un tel système était, de part sa fonction de boucle
> de rattrapage, de diminuer sensiblement (environ dans un rapport 100 en
> considérant un freinage parfait) la probabilité de franchissement d'un
> signal d'arrêt fermé.

The system was to guarantee:

* the **stop** of trains before closed stop signals, or at least before the
  protected point;
* the respect of **permanent or temporary speed limits** imposed by
  signalling or by the train running book
* acting **automatically** on driver error but **not intervening** when the
  driver follows the rules — it must remain transparent.

### Origins and the 1985 accidents

> Dés 1980, les Directions du Matériel et de l'Equipement de la SNCF
> réfléchissent à un système basé sur la transmission ponctuelle
> « crocodile-brosse ». Une expérimentation sur 15 locomotives et 110 signaux
> débute en 1985.
>
> Cette même année, deux accidents vont contraindre la SNCF à expérimenter un
> système de contrôle de vitesse existant afin de déboucher rapidement vers
> une généralisation à l'ensemble du réseau.
>
> Accident d'Argenton le 31 août 1985 (43 tués): Le train Paris–Port-Bou a
> déraillé alors qu'il circulait à 95 km/h sur un appareil de voie sur lequel
> la vitesse prescrite par la signalisation en place était de 30 km/h.
>
> Accident de Novéant le 06 septembre 1985: Un train Métrolor Nancy–Metz
> déraille à 118 km/h sur une aiguille. Le mécanicien n'avait pas observé le
> tableau indicateur de vitesse à 30 km/h.

### The Swedish origin (2.1)

> La Direction de la SNCF décide, en janvier 1986, d'expérimenter, sur la
> ligne Paris-Le Havre, un système de contrôle de vitesse développé par la
> société suédoise Ericson (les licences suédoises avaient été achetées par
> la société JEUMONT-SCHNEIDER absorbée par ALSTHOM devenu aujourd'hui
> ALSTOM). Il s'agit d'un système de contrôle continu de la vitesse du train
> avec transmission ponctuelle par balises. […] Il faut appelé contrôle de
> vitesse à balises à télégrammes (KVB, la lettre K est utilisée en
> abréviation du mot contrôle à la SNCF pour distinguer de la lettre C
> réservée au mot commande).
>
> Ce système était, à l'époque, le seul satisfaisant au plan des coûts, des
> délais et de l'expérience acquise en vrai grandeur (la quasi-totalité du
> réseau des chemins de fer suédois (SJ) ainsi qu'une partie des réseaux
> finlandais et norvégiens étaient équipés).

Field tests ran **from 1987**: full system on the **Poissy–Vernon** section,
and on **Vernon–Rouen RD** (a "dusting"/saupoudrage section where only
high-risk points are equipped, to observe driver behaviour). Service start on
Paris–Le Havre: **end of 1990** (2.1). The « K » naming convention (K =
*contrôle*, C reserved for *commande*) confirms and matches what the Wikipedia
article reports.

### Adaptations for generalisation (2.2)

Key changes to the Swedish system to deploy it SNCF-wide:

* speed-limit supervision must **differentiate train categories** (TGV 220,
  ME160…);
* discrimination of stop signals: automatic-block *carrés* (crossing control
  + 30 km/h to the next end-of-block signal), manual-block carrés/sémaphores
  (crossing control only), automatic-block sémaphores (30 km/h to next
  end-of-block);
* the **service-braking curve was dropped** (avoids equipping engines with
  service-brake servo);
* simplified data entry: the brake reaction time is replaced by the **train
  category** (automotrice, marchandise, messagerie, voyageur) + length, from
  which the software estimates brake reaction time;
* the threshold speed of the controlled approach rate was raised from 10 to
  **15 km/h**;
* electromagnetic compatibility: on fundamental frequency 27 MHz, its
  harmonic 2 (54 MHz) disturbed cab television in the 47–68 MHz band → filters
  added;
* in **1990**, the plain-text speed display was replaced by a minimal display
  ("visu mini") because of possible incoherences between displayed rates and
  signalling-imposed rates (2.2).

## 2. Functional response (3.1)

### Transmission modes (3.1.1)

Two transmission modes:

* **punctual** (KVB): balise-to-train at defined points — the state of
  signalled signals downstream is only known when the mobile *passes* them, so
  the driver must keep following closed-announcement procedures until the
  announced signal is crossed (even if it is open);
* **continuous** (KVBP): coded current in the rails, overlaid on track
  circuits — signal states downstream are known in real time (3.1.4).

The KVB on-board computer and its visualizers also carry information for
on-board automations: TVM arming on cab-signalling lines, door and variable
stepping management, toilet-door locking in tunnels, TGV air-tightness devices,
radio channel switching…

### Trackside equipment — « sol » (3.1.2)

> Les informations sont transmises depuis le sol à l'aide de points
> d'informations. Ces points d'informations sont constitués de balises par
> groupe de 2 à 5. Le minimum de 2 s'explique par la nécessité de connaître
> dans quel sens est lu le point d'information par le mobile.

* **Fixed balises** when the transmitted information is invariable;
  **switchable balises** otherwise, connected to a **coder** that reads the
  signal lamp states (and some safety-installation positions);
* balises need **no power source** — they are energised by the train antenna;
* points of information are placed at every signal foot and wherever a
  regulatory prescription applies (switch point, successive switch clearance,
  axis of a passenger building…).

**Ground data** are of two types:

* a **target speed** (*vitesse but*) completed by a **target distance**
  (*distance but*, plus a **target profile** when not level) — together a
  « point but »;
* an **execution speed** (*vitesse d'exécution*) controlling that speed
  immediately; a zero execution speed is the **stop-signal crossing control**.

### On-board equipment — « bord » (3.1.3)

* **Antenna**: continuously emits a frequency that feeds the balise by
  electromagnetic induction; the balise, once energised, transmits its
  information to the antenna. Without an antenna, the balises transmit
  nothing (hence no ground power).
* **On-board computer** (*calculateur*): performs the controls from balise
  telegrams.
* **Data panel** (*panneau de données*): train characteristics — **class**
  (automotrice, marchandise, messagerie, voyageur), **max speed** (in tens of
  km/h), **length** (in hundreds of metres), **deceleration coefficient** (in
  hundredths of m/s²), presence of the **electropneumatic brake**. (On EMUs
  there is no data panel: the computer knows them.) This is the real-world
  basis of the game's parametrisation idea.
* **Visualisation panel** (*panneau de visualisation*): informs the driver of
  the KVB operating mode.

### The three controls (3.1.4)

> Le calculateur du KVB assure trois types de contrôles:
> - le contrôle des décélérations,
> - le contrôle des vitesses d'exécution,
> - le contrôle des franchissements des signaux d'arrêt non permissifs.

**Deceleration control (courbes d'alerte / de contrôle):**

> Dès qu'une vitesse but est traitée, le calculateur contrôle […] si la
> distance qui reste à parcourir jusqu'au point but est suffisante […] pour
> pouvoir respecter la vitesse but. Si cette distance devient insuffisante il
> avertit le mécanicien puis déclenche les opérations d'arrêt automatique 5
> secondes après si la vitesse n'a pas chutée de manière suffisante.
> L'enveloppe des distances minimales (avertissement du mécanicien et
> déclenchement des opérations d'arrêt automatique) constitue sur un diagramme
> distance/vitesse des paraboles ce qui fait que, dans le langage courant, on
> parle des courbes KVB (respectivement courbe d'alerte et courbe de
> contrôle).

When several target speeds are being treated, the curves "superpose" and the
**lowest speed wins** for both curves.

**Execution-speed control:**

> Lorsque la vitesse contrôlée est dépassée de 5 km/h, le mécanicien est
> averti par un signal sonore. Lorsque la vitesse contrôlée est dépassée de
> 10 km/h le calculateur déclenche les opérations d'arrêt automatique.

This is the **+5 km/h alarm / +10 km/h emergency-brake** logic — directly
transposable to a game module.

**Stop-signal crossing control:** when a zero execution speed of a non-
permissive stop signal is processed, the computer triggers automatic stop
operations.

### Approach-rate substitution (3.1.4)

Because the transmission is punctual, the deceleration curve for a zero target
speed must be **interrupted** near the (possibly re-opened) signal: it is
replaced by an **execution-speed control**, chosen by the distance from the
stop signal to the first protected point:

* **30 km/h** (alarm at 35, automatic stop at 40) when the distance is
  **> 200 m** (bon glissement);
* **10 km/h** (alarm at 12.5, automatic stop at 15) when the distance is
  **< 200 m** (mauvais glissement).

The substitution character is given by the point of information of the
*announcement* signal, and shown on the visualizer.

**The PROX balise (« balise X »):** because stop signals with *mauvais
glissement* are mostly in dense circulation zones, the 10 km/h constraint was
moved to a point of information called **PROX**, placed as close as possible
to the stop signal (max 200 m), which transmits only if the stop signal is
still closed when approached — displayed as "000" on the auxiliary visualizer
at the latest when approaching the closed stop signal.

### Visualisation (3.1.5)

Two panels: the **auxiliary visualizer (yellow)** mainly for deceleration
control; the **main visualizer (green)** mainly for execution-speed control.
Displayed indications ("visu mini"):

* "---" — speed control active (Vmax ≤ 160 km/h);
* "00" / "000" — closed-stop-signal announcement with 40 / 15 km/h approach;
* "b" — control active for V > 160 km/h;
* "p" — pre-announcement control (or 160 km/h control for trains allowed
  above 160).

Lamps / sounds for degraded or misbehaviour detection: exceeding the execution
speed by 5 km/h, automatic-stop operations triggered, ground-equipment fault,
on-board fault.

## 3. Investment phasing (3.2)

* Risk reduction per invested € is decreasing, so investment was guided by an
  efficiency study aiming at a **38 % then 78 %** carré-crossing risk
  reduction, in two stages:
  * **1st stage** (project approved December 1988): **5 000 signals** on
    electrified lines (3 500 by danger criteria around Paris + the Paris–Le
    Havre, Paris–Marseille, Paris–Bordeaux, Paris–Lille and Paris–Aulnoye
    axes; 1 000 pre-announcement signals replacing CSEE balises; 350 dead-end
    tracks; the rest with signalling-rework operations) and **3 700 electric
    traction units**. Closed in **1995**.
  * **2nd stage** (approved 1992, after the **Melun** accident in 1990):
    **12 000 additional signals** on all electrified-track carrés, the rest of
    the electric fleet plus part of the diesel fleet.
  * Investment order of magnitude: 2.2 GF (1st stage), 2.7 GF (2nd, due end
    2003).

### KVB-SN (3.2.3)

From **1993**, GEC ALSTHOM + SNCF developed a **digital** trackside line
(KVB-SN, *Sol Numérique*; the previous generation renamed KVB "analogique"):

* much fewer balises, cheaper and more reliable;
* **total compatibility**: on-board software adapted so engines read both
  analogue and digital balises;
* since **1996** the programme uses it, saving **20–30 %** on complex and
  simple signals (several signals to one coder).

## 4. Notes for the didactic model

* The exact © curves are parabolas on a distance/speed diagram — the README's
  "not public" statement refers to the precise SNCF parametrisation, not to
  the *principle* (which is public and described here: alert curve and
  **+5 s** delayed automatic-stop curve on insufficient deceleration).
* The **+5 / +10 km/h** execution-speed logic and the **30/10 km/h**
  approach-rate substitution are public and give the game module its concrete
  thresholds.
* The driver's train-category data panel is the real-world basis for the
  parametrisation step the design doc proposes.
