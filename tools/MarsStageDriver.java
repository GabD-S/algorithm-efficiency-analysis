import java.awt.Robot;
import java.awt.event.InputEvent;
import java.awt.event.KeyEvent;
import java.io.File;
import java.util.Locale;
import java.util.concurrent.TimeUnit;

public class MarsStageDriver {
    private static final int BUTTON1 = InputEvent.BUTTON1_DOWN_MASK;

    public static void main(String[] args) throws Exception {
        if (args.length != 4) {
            System.err.println("Uso: java MarsStageDriver <mars-jar> <asm-file> <blank|loaded|assembled|ran> <pause-seconds>");
            System.exit(1);
        }

        String marsJar = args[0];
        String asmFile = new File(args[1]).getAbsolutePath();
        String stage = args[2].toLowerCase(Locale.ROOT);
        int pauseSeconds = Integer.parseInt(args[3]);

        Process mars = new ProcessBuilder("java", "-jar", marsJar)
                .redirectErrorStream(true)
                .inheritIO()
                .start();

        Robot robot = new Robot();
        robot.setAutoDelay(120);

        Thread.sleep(5000);
        focusMars(robot);

        if (stage.equals("blank")) {
            hold(stage, pauseSeconds);
            closeMars(robot, mars);
            return;
        }

        openFile(robot, asmFile);
        Thread.sleep(3000);
        if (stage.equals("loaded")) {
            hold(stage, pauseSeconds);
            closeMars(robot, mars);
            return;
        }

        pressKey(robot, KeyEvent.VK_F3);
        Thread.sleep(3000);
        if (stage.equals("assembled")) {
            hold(stage, pauseSeconds);
            closeMars(robot, mars);
            return;
        }

        pressKey(robot, KeyEvent.VK_F5);
        Thread.sleep(4000);
        if (stage.equals("ran")) {
            hold(stage, pauseSeconds);
            closeMars(robot, mars);
            return;
        }

        throw new IllegalArgumentException("Estagio desconhecido: " + stage);
    }

    private static void hold(String stage, int pauseSeconds) throws InterruptedException {
        System.out.println("READY:" + stage);
        System.out.flush();
        Thread.sleep(pauseSeconds * 1000L);
    }

    private static void closeMars(Robot robot, Process mars) throws InterruptedException {
        combo(robot, KeyEvent.VK_ALT, KeyEvent.VK_F4);
        if (!mars.waitFor(3, TimeUnit.SECONDS)) {
            mars.destroy();
            if (!mars.waitFor(2, TimeUnit.SECONDS)) {
                mars.destroyForcibly();
            }
        }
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

        throw new IllegalArgumentException("Caractere nao suportado: " + c);
    }

    private static void shiftCombo(Robot robot, int keyCode) {
        robot.keyPress(KeyEvent.VK_SHIFT);
        robot.keyPress(keyCode);
        robot.keyRelease(keyCode);
        robot.keyRelease(KeyEvent.VK_SHIFT);
    }
}
