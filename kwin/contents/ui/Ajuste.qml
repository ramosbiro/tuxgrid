// Le o ajuste do script. Fica a parte porque o "KWin" que tem o readConfig some quando o arquivo importa org.kde.kwin com esse nome.
import QtQuick

QtObject {
    function le(nome) { return KWin.readConfig(nome, ""); }
}
