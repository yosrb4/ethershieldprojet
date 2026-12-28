# Rapport d'audit : tx.origin — VulnerableWallet.sol

## Description
La fonction `transfer()` verifie l'identite du proprietaire avec
`tx.origin` au lieu de `msg.sender`. Un attaquant peut piéger le
proprietaire (lien, faux site, fonction "cadeau") pour qu'il appelle
sans le savoir un contrat intermediaire, qui lui-meme appelle
`transfer()`. Comme `tx.origin` remonte jusqu'a la victime d'origine,
la verification reussit alors que ce n'est pas elle qui controle
reellement l'action.

## Severite
Haute (Critique) — vol total des fonds du wallet.

## Impact
Si le proprietaire du wallet clique sur un lien malveillant (phishing),
l'integralite de ses fonds peut etre transferee a l'attaquant, sans
aucune action volontaire de sa part au niveau du contrat.

## Preuve (Proof of Concept)
- Outil 1 : Slither -> detecteur `tx-origin` confirme
- Outil 2 : Test Forge `test_ExploitStealsWallet()` (PASS) :
  - Wallet avant attaque : 10 ETH (fonds de l'owner)
  - L'owner appelle (sans le savoir) attacker.claimReward()
  - Wallet apres attaque : 0 ETH
  - Solde de l'attaquant : 10 ETH

## Classement des findings Slither
| Detecteur   | Statut        | Gravite |
|-------------|---------------|---------|
| tx-origin   | Vrai positif  | Haute   |

## Correctif (etape 4/fix)
- Remplacer `tx.origin == owner` par `msg.sender == owner`.

## Validation
A completer en etape 5/retest.

## Validation (etape 5/retest) - COMPLETE
- test_ExploitFailsOnSecureWallet() : PASS -> l'exploit echoue (revert)
  grace au remplacement de tx.origin par msg.sender
- test_HonestTransferStillWorks() : PASS -> un transfert honnete
  par le vrai proprietaire fonctionne toujours
- Conclusion : la faille tx.origin est corrigee.
