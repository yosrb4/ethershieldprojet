# Rapport d'audit : Front-running (VulnerableReward)

## 1. Description
`VulnerableReward` détient une récompense en ETH. La première personne qui appelle
`solve()` avec la bonne solution remporte tout le solde du contrat.

## 2. Cause racine
La solution est envoyée en clair dans les données de la transaction. Elle est donc
visible dans le mempool avant d'être minée. La récompense va au premier `msg.sender`
exécuté, sans aucun lien entre la solution et la personne qui l'a trouvée.

## 3. Impact
- Vol de la totalité de la récompense par un attaquant qui n'a rien résolu.
- L'utilisateur honnête voit sa transaction échouer et paie quand même le gas.

## 4. Preuve
Test Forge : `test/05-frontrunning/FrontRunning.t.sol`
- `test_NormalSolve_Works` : sans attaquant, Alice gagne la récompense.
- `test_FrontRunning_StealsReward` : le contrat `Attacker` passe en premier avec la
  solution d'Alice, sa transaction échoue avec `Deja resolu`.

L'ordre des transactions est simulé par l'ordre des appels dans le test ;
`vm.txGasPrice` illustre seulement le gas plus élevé payé par l'attaquant.

## 5. Résultats Slither (reports/slither_frontrunning_vulnerable.txt)
| Détecteur | Classification | Remarque |
|---|---|---|
| arbitrary-send-eth (solve) | Lié à la faille, ne l'identifie pas | L'envoi à `msg.sender` est voulu ; le problème est l'ordre des transactions |
| locked-ether (Attacker) | Vrai constat, hors périmètre | Le contrat attaquant n'a pas de fonction de retrait |
| low-level-calls (solve) | Informationnel | `call` utilisé pour envoyer l'ETH, résultat vérifié |
| immutable-states (Attacker.target) | Optimisation de gas | Sur le contrat attaquant, sans impact sur la sécurité |
| Front-running | Vrai positif non détecté par Slither | Confirmé par le test d'exploitation |

Conclusion : l'analyse statique seule ne suffit pas, la revue manuelle et les tests
d'exploitation sont nécessaires.

## 6. Sévérité
Élevée : perte de la totalité de la récompense (à ajuster en équipe).