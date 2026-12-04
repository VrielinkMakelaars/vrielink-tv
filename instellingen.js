/* =====================================================================
   INSTELLINGEN VRIELINK TV
   Dit bestand mag je openen en aanpassen met Kladblok
   (rechtermuisknop > Openen met > Kladblok). Na opslaan neemt de tv
   de wijziging binnen een paar minuten vanzelf over.

   Let op: laat de aanhalingstekens "..." en komma's staan.
   ===================================================================== */

var INSTELLINGEN = {

  /* ---------- 1. OPENINGSTIJDEN ----------------------------------------
     Buiten deze tijden is het scherm zwart (de tv blijft gewoon aan).
     Gesloten op een dag? Zet daar: []
     Twee blokken op één dag kan ook: [["07:00","12:00"], ["13:00","20:00"]]
     (Tijden nu: zoals de fysio naast ons, gang/wachtkamer.)                   */
  openingstijden: {
    maandag:   [["07:00", "20:00"]],
    dinsdag:   [["07:00", "20:00"]],
    woensdag:  [["07:00", "20:00"]],
    donderdag: [["07:00", "20:00"]],
    vrijdag:   [["07:00", "17:00"]],
    zaterdag:  [["08:00", "12:00"]],
    zondag:    []
  },

  /* Losse dagen dat het scherm de hele dag zwart moet zijn
     (feestdagen e.d.). Schrijfwijze: "jaar-maand-dag".                    */
  geslotenOp: [
    "2026-12-25", "2026-12-26", "2027-01-01"
  ],


  /* ---------- 2. TEMPO --------------------------------------------------- */
  fotosPerWoning: 3,       // hoeveel foto's per woning na elkaar
  secondenPerFoto: 4,      // 3 foto's x 4 sec = 12 sec per woning
  secondenPerProject: 16,  // hoe lang een nieuwbouwproject in beeld blijft
  projectNaElke: 3,        // na elke 3 woningen komt er een project langs


  /* ---------- 3. WAT LATEN WE ZIEN -------------------------------------- */
  toonBeschikbaar: true,
  toonVerkochtOnderVoorbehoud: true,
  toonVerkocht: false,     // verkochte woningen (los van projecten) tonen?


  /* ---------- 4. NIEUWBOUW / PROJECTEN -----------------------------------
     Woningen die bij een project horen krijgen geen eigen dia, maar staan
     samen op één projectdia met per woning de status.
     De codes ("weidebeek-6") zijn het laatste stuk van het webadres:
     vrielinkmakelaars.nl/woningen/weidebeek-6/                            */
  projecten: [
    {
      label: "Nieuwbouw",
      naam: "Weidebeek & Scholtensweg",
      plaats: "Wesepe",
      regel: "Appartementen met aardwarmte",
      woningen: [
        "weidebeek-6", "weidebeek-8", "weidebeek-10",
        "weidebeek-12", "weidebeek-14", "weidebeek-16",
        "scholtensweg-3", "scholtensweg-3-a", "scholtensweg-5",
        "scholtensweg-5-a", "scholtensweg-7", "scholtensweg-7-a"
      ]
    },
    {
      label: "Nieuw opgeleverd",
      naam: "Erasmusstraat",
      plaats: "Deventer",
      regel: "Jaren-dertigwoningen, casco opgeleverd",
      woningen: [ "erasmusstraat-35", "erasmusstraat-37", "erasmusstraat-39" ]
    }
  ],


  /* ---------- 5. STATUS ZELF OVERSCHRIJVEN -------------------------------
     Normaal komt de status automatisch van de website.
     Weet je het eerder (bijv. getekend, bedenktijd loopt)? Zet het hier.
     Mogelijk: "beschikbaar", "verkocht onder voorbehoud", "verkocht",
               "verborgen" (helemaal niet tonen)
     Haal de regel weer weg zodra de website klopt.                        */
  handmatigeStatus: {
    // Erasmusstraat staat op de website als "ingetrokken", maar is wel te koop:
    "erasmusstraat-35": "beschikbaar",
    "erasmusstraat-37": "beschikbaar",
    "erasmusstraat-39": "beschikbaar",
    // staat op de website als "ingetrokken tijdelijk", maar staat wel op Funda:
    "rijksstraatweg-194": "beschikbaar",
    // definitief verkocht, website loopt achter:
    "kosterstraat-10": "verkocht"
  },


  /* ---------- 6. WONINGEN DIE (NOG) NIET OP DE WEBSITE STAAN --------------
     Deze worden niet automatisch bijgewerkt: verkocht? Pas hier de status
     aan of haal het blok weg. Foto's komen van Funda.                     */
  extraWoningen: [
    {
      titel: "Rijksstraatweg 27", plaats: "Olst", prijs: "\u20ac 749.000 k.k.",
      woonopp: "180 m\u00b2", slaapkamers: 3, status: "beschikbaar",
      fotos: [
        "https://cloud.funda.nl/valentina_media/238/501/884.jpg?options=width=1440",
        "https://cloud.funda.nl/valentina_media/238/501/996.jpg?options=width=1440",
        "https://cloud.funda.nl/valentina_media/238/501/909.jpg?options=width=1440"
      ]
    },
    {
      titel: "Rijksstraatweg 75", plaats: "Olst", prijs: "\u20ac 385.000 k.k.",
      woonopp: "87 m\u00b2", slaapkamers: 2, status: "beschikbaar",
      fotos: [
        "https://cloud.funda.nl/valentina_media/237/749/284.jpg?options=width=1440",
        "https://cloud.funda.nl/valentina_media/237/749/422.jpg?options=width=1440",
        "https://cloud.funda.nl/valentina_media/237/749/361.jpg?options=width=1440"
      ]
    }
  ],


  /* ---------- 7. SCHERM -------------------------------------------------
     Staat het beeld op zijn kant en kun je dat in Windows niet draaien?
     Zet dan 90 of 270. Normaal: 0                                         */
  schermDraaien: 0
};
