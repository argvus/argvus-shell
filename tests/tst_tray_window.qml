import QtQuick
import QtTest
import "../src/usr/share/argvus/taskbar/quickshell/TrayWindow.js" as TrayWindow

TestCase {
    name: "TrayWindow"

    function test_matching() {
        const telegram = { address: "0x1", wayland: { appId: "org.telegram.desktop" } };
        const steam = { address: "0x2", lastIpcObject: { class: "Steam" } };
        compare(TrayWindow.find("TelegramDesktop", [steam, telegram]), telegram);
        compare(TrayWindow.find("steam", [telegram, steam]), steam);
        compare(TrayWindow.find("", [steam]), null);
        compare(TrayWindow.find("steam", [telegram]), null);
        compare(TrayWindow.find("steam", [steam, steam]), null);
    }
}
