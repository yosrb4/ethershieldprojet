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
## 7. Correctif
Correction dans `src/05-frontrunning/SecureReward.sol` : schéma commit-reveal.

- `commit()` : le joueur publie seulement `keccak256(abi.encode(adresse, solution, salt))`.
  La solution reste secrète.
- `reveal()` : au moins un bloc plus tard, le joueur révèle la solution et le salt.
  L'empreinte étant liée à `msg.sender`, copier la révélation ne sert à rien.

## 8. Validation
Tests Forge : `test/05-frontrunning/FrontRunningSecure.t.sol` (4 tests, tous passés).
- `test_HonestUserWins` : un utilisateur honnête gagne la récompense.
- `test_AttackerCannotCopyReveal` : la copie échoue avec `Aucun commit`.
- `test_AttackerCannotRevealInSameBlock` : un commit tardif ne peut pas être révélé
  dans le même bloc.
- `testFuzz_StrangerCannotSteal` : 256 adresses aléatoires sans commit sont rejetées.

Résultat global : 6 tests passés (2 sur la version vulnérable, 4 sur la version corrigée).

### Résultats Slither sur la version corrigée (reports/slither_frontrunning_fixed.txt)
| Détecteur | Classification | Remarque |
|---|---|---|
| incorrect-equality (reveal) | Faux positif | La comparaison exacte de deux hashs est nécessaire au commit-reveal |
| locked-ether (AttackerSecure) | Vrai constat, hors périmètre | Contrat attaquant de laboratoire |
| low-level-calls (reveal) | Faux positif | Résultat vérifié, état mis à jour avant l'appel (CEI) |

## 9. Limites résiduelles
- Un attaquant peut voir une révélation, faire son propre commit, puis révéler au bloc
  suivant si la transaction de la victime est toujours en attente (gas trop bas ou
  censure par un validateur).
- Le salt doit être aléatoire et gardé secret jusqu'à la révélation.
- Si personne ne trouve la solution, la récompense reste bloquée (pas d'expiration).
- Deux transactions sont nécessaires, donc plus de gas.
