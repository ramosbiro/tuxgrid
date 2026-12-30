// Porta de entrada. O KWin guarda este arquivo na memoria ate o fim da sessao; por isso ele nao muda, e o programa
// (tuxtiles.qml) e carregado com um endereco novo a cada vez: assim uma atualizacao vale na hora, sem sair e entrar.
import QtQuick

QtObject {
    id: entrada
    property var programa: null
    Component.onCompleted: {
        const c = Qt.createComponent("tuxtiles.qml?" + Date.now());
        if (c.status === Component.Ready) programa = c.createObject(entrada); else console.error("TuxTiles: " + c.errorString());
    }
    Component.onDestruction: if (programa) programa.destroy()
}
