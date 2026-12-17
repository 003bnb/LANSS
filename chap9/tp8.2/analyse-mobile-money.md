# Analyse de l'en-tête « Mobile Money »

## 1. En-tête fourni par l'énoncé (exercice sur papier)

```text
Return-Path: <bounce@mailer-promo.example>
Received: from mx.camtrust.cm (mx.camtrust.cm [198.51.100.2])
	by mbox.camtrust.cm; Mon, 5 Oct 2026 08:14:09 +0100
Received: from smtp.mailer-promo.example (unknown [192.0.2.77])
	by mx.camtrust.cm with ESMTP; Mon, 5 Oct 2026 08:14:07 +0100
Authentication-Results: mx.camtrust.cm; spf=pass smtp.mailfrom=mailer-promo.example;
	dkim=pass header.d=mailer-promo.example; dmarc=none header.from=camtrust-cm.com
From: "Service Client CamTrust" <service.client@camtrust-cm.com>
Reply-To: verification.momo@secure-momo.example
Subject: URGENT : votre compte Mobile Money sera suspendu
```

| Question | Réponse |
|---|---|
| Qui a réellement envoyé ce message ? | Un service d'envoi en masse : `smtp.mailer-promo.example`, IP `192.0.2.77`. Le `Return-Path` pointe aussi vers `bounce@mailer-promo.example`. Ce n'est pas la banque. |
| Pourquoi SPF et DKIM sont-ils « pass » ? | Ils sont valides pour le domaine expéditeur réel `mailer-promo.example` (SPF sur `smtp.mailfrom`, DKIM `header.d=mailer-promo.example`). Ils prouvent seulement que le message vient de ce service d'envoi, pas de CamTrust. |
| Que révèle le domaine du From: ? | `camtrust-cm.com` est un domaine sosie de `camtrust.cm` (tiret au lieu du point). Il n'appartient pas à la banque et ne publie aucune politique DMARC (`dmarc=none`). La DMARC de `camtrust.cm` ne s'applique pas. |
| Que révèle le Reply-To: ? | `verification.momo@secure-momo.example` : un troisième domaine, différent du From. Les réponses partent vers un domaine contrôlé par l'attaquant. |
| Quelle ligne est fiable ? | La ligne `Authentication-Results` (ajoutée par `mx.camtrust.cm`) et les lignes `Received` ajoutées par les serveurs de la banque (`mx.camtrust.cm`, `mbox.camtrust.cm`). `From` et `Reply-To` sont écrits par l'expéditeur et peuvent être falsifiés. |

Conclusion : SPF et DKIM passent uniquement pour `mailer-promo.example`. Le From usurpe un domaine sosie sans DMARC et le Reply-To détourne les réponses. C'est un hameçonnage « Mobile Money ».

## 2. En-tête réel du message forgé dans le lab (cas 3)

```text
Received: from webmail.mtn-mobilemoney.cam (unknown [10.10.100.10])
	by mx.partenaire.lab (Postfix) with ESMTP id 70495401BE
	 for <root@partenaire.lab>; Wed, 16 Dec 2026 04:33:57 +0000 (UTC)
Authentication-Results: mx.partenaire.lab;
	dkim=none;
	spf=none (...) smtp.mailfrom=service@mtn-mobilemoney.cam;
	dmarc=none
From: "Mobile Money" <service@mtn-mobilemoney.cam>
Reply-To: collect@evil-domain.com
Subject: URGENT: votre compte Mobile Money sera bloque
```

1. Received : HELO `webmail.mtn-mobilemoney.cam` sans PTR (`RDNS_NONE`, `HFILTER_HOSTNAME_UNKNOWN`), IP réelle 10.10.100.10.
2. From : domaine `mtn-mobilemoney.cam` sans A/MX, sans SPF, DKIM ni DMARC.
3. Reply-To : `collect@evil-domain.com`, différent du From.
4. Objet : urgence artificielle.
5. Corps : lien `http://mtn-mobilemoney.cam/verif` en HTTP, domaine non lié au vrai opérateur.
6. Authentification : `spf=none`, `dkim=none`, `dmarc=none`.
7. Verdict Rspamd : score 7.30/15, action `add header`, `X-Spam: Yes`, `X-Spam-Level: *******`.

Indicateurs d'hameçonnage : domaine trompeur/inexistant, aucune politique d'authentification, Reply-To détourné, urgence et menace, lien HTTP suspect.

Action : ne pas cliquer, ne pas répondre ; classer en quarantaine ou supprimer ; ajouter une règle bloquant les domaines sans SPF ni DKIM qui se présentent comme Mobile Money.
