import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// Gestor del reproductor activo (Mpris). El shell sincroniza isPlaying.
QtObject {
    id: root

    property var players: Mpris.players.values
    property QtObject activePlayer: {
        for (let i = 0; i < players.length; i++) {
            let p = players[i]
            if (p && p.isPlaying) return p
        }
        return players.length ? players[0] : null
    }

    property bool isPlaying: activePlayer?.isPlaying ?? false
    readonly property string title: activePlayer?.trackTitle ?? ""
    readonly property string artist: activePlayer?.trackArtist ?? ""
    readonly property string album: activePlayer?.trackAlbum ?? ""
    readonly property string artUrl: activePlayer?.trackArtUrl ?? ""
    readonly property bool canPrev: activePlayer?.canGoPrevious ?? false
    readonly property bool canNext: activePlayer?.canGoNext ?? false
    readonly property bool canToggle: activePlayer?.canTogglePlaying ?? false

    function toggle() { if (canToggle) activePlayer.togglePlaying() }
    function prev() { if (canPrev) activePlayer.previous() }
    function next() { if (canNext) activePlayer.next() }

    onPlayersChanged: { console.log("[MprisService] players:", players.length) }
}
