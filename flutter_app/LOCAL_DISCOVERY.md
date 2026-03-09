# Découverte locale (mDNS)

L’app découvre les parties sur le LAN via **mDNS** en interrogeant le type de service `_mafia._udp.local` (voir constante `kMafiaServiceType` dans `mdns_discovery_service.dart`).

## Côté client (Flutter)

- **LocalDiscoveryScreen** utilise **MdnsDiscoveryService** : au chargement, `startScan()` interroge `_mafa._udp.local`.
- Les hôtes trouvés (PTR → SRV → A) s’affichent dans la liste ; un tap ouvre le **Lobby** avec `roomId` et `serverUrl` (http://IP:port).
- Pour rejoindre une partie locale, le Socket doit se connecter à cette `serverUrl` (à brancher dans le provider Socket si ce n’est pas déjà fait).

## Annoncer une partie (hôte)

Pour qu’une partie apparaisse en « Partie locale », un processus doit **publier** le service mDNS sur le réseau.

### Option 1 : Outil externe

Sur la machine qui héberge le serveur de jeu (ou le même réseau) :

- **Avahi** (Linux) : `avahi-publish -s "Ma Partie" _mafia._udp 3000`
- **dns-sd** (macOS) : `dns-sd -R "Ma Partie" _mafia._udp local 3000`
- **Windows** : script PowerShell ou outil Bonjour pour enregistrer un service `_mafia._udp` sur le port du backend.

### Option 2 : Backend Node.js

Ajouter un module qui enregistre le service mDNS quand une room est créée (package `multicast-dns` en mode « advertise ») : publier un PTR `_mafia._udp.local` → nom de la room, et un SRV pointant vers l’IP/port du serveur.

Sans annonce mDNS, l’écran « Partie locale » restera vide ; les joueurs peuvent toujours se connecter en **En ligne** avec l’IP du serveur si vous la partagez.
