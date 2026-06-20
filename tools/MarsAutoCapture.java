import java.awt.AWTException;
import java.awt.Robot;
import java.awt.event.InputEvent;
import java.awt.event.KeyEvent;
import java.io.File;
import java.io.IOException;

public class MarsAutoCapture {
    private static final int BUTTON1 = InputEvent.BUTTON1_DOWN_MASK;

    public static void main(String[] args) throws Exception {
        if (args.length != 3) {
            System.err.println("Uso: java MarsAutoCapture <mars-jar> <asm-file> <output-dir>");
            System.exit(1);
        }

        String marsJar = args[0];
        String asmFile = new File(args[1]).getAbsolutePath();
        File outputDir = new File(args[2]);
        outputDir.mkdirs();

        Process mars = new ProcessBuilder("java", "-jar", marsJar)
                .redirectErrorStream(true)
                .start();

        Runtime.getRuntime().addShutdownHook(new Thread(() -> mars.destroy()));

        Robot robot = new Robot();
        robot.setAutoDelay(120);

        Thread.sleep(5000);
        focusMars(robot);
        capture(outputDir, "00_mars_blank_gui.png");

        openFile(robot, asmFile);
        Thread.sleep(2500);
        capture(outputDir, "01_mars_file_loaded.png");

        pressKey(robot, KeyEvent.VK_F3);
        Thread.sleep(2500);
        capture(outputDir, "02_mars_after_assemble.png");

        pressKey(robot, KeyEvent.VK_F5);
        Thread.sleep(2500);
        capture(outputDir, "03_mars_after_run.png");

        altF4(robot);
        mars.waitFor();
    }

    private static void focusMars(Robot robot) {
        robot.mouseMove(180, 120);
        leftClick(robot);
    }

    private static void openFile(Robot robot, String asmFile) throws InterruptedException {
        combo(robot, KeyEvent.VK_CONTROL, KeyEvent.VK_O);
        Thread.sleep(1800);
        typeString(robot, asmFile);
        pressKey(robot, KeyEvent.VK_ENTER);
    }

    private static void leftClick(Robot robot) {
        robot.mousePress(BUTTON1);
        robot.mouseRelease(BUTTON1);
    }

    private static void pressKey(Robot robot, int keyCode) {
        robot.keyPress(keyCode);
        robot.keyRelease(keyCode);
    }

    private static void combo(Robot robot, int modifier, int keyCode) {
        robot.keyPress(modifier);
        robot.keyPress(keyCode);
        robot.keyRelease(keyCode);
        robot.keyRelease(modifier);
    }

    private static void altF4(Robot robot) {
        combo(robot, KeyEvent.VK_ALT, KeyEvent.VK_F4);
    }

    private static void capture(File outputDir, String name) throws IOException, InterruptedException {
        String display = System.getenv().getOrDefault("DISPLAY", ":0");
        File output = new File(outputDir, name);
        Process p = new ProcessBuilder("import", "-display", display, "-window", "root", output.getAbsolutePath())
                .inheritIO()
                .start();
        int exit = p.waitFor();
        if (exit != 0) {
            throw new IOException("Falha ao capturar tela com import, exit=" + exit);
        }
    }

    private static void typeString(Robot robot, String text) {
        for (char c : text.toCharArray()) {
            typeChar(robot, c);
        }
    }

    private static void typeChar(Robot robot, char c) {
        switch (c) {
            case '/': pressKey(robot, KeyEvent.VK_SLASH); return;
            case '.': pressKey(robot, KeyEvent.VK_PERIOD); return;
            case '-': pressKey(robot, KeyEvent.VK_MINUS); return;
            case '_': shiftCombo(robot, KeyEvent.VK_MINUS); return;
            case ':': shiftCombo(robot, KeyEvent.VK_SEMICOLON); return;
            case ' ': pressKey(robot, KeyEvent.VK_SPACE); return;
            default:
                break;
        }

        if (Character.isDigit(c)) {
            pressKey(robot, KeyEvent.VK_0 + (c - '0'));
            return;
        }

        if (Character.isLetter(c)) {
            boolean upper = Character.isUpperCase(c);
            int key = KeyEvent.VK_A + (Character.toUpperCase(c) - 'A');
            if (upper) {
                shiftCombo(robot, key);
            } else {
                pressKey(robot, key);
            }
            return;
        }

        throw new IllegalArgumentException("Caractere nao suportado para digitacao automatica: " + c);
    }

    private static void shiftCombo(Robot robot, int keyCode) {
        robot.keyPress(KeyEvent.VK_SHIFT);
        robot.keyPress(keyCode);
        robot.keyRelease(keyCode);
        robot.keyRelease(KeyEvent.VK_SHIFT);
    }
}
