package com.roll20app.vttvault;

import android.app.Dialog;
import android.content.Context;
import android.graphics.Color;
import android.graphics.Typeface;
import android.view.Gravity;
import android.view.ViewGroup;
import android.view.Window;
import android.widget.Button;
import android.widget.GridLayout;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

import java.util.ArrayList;
import java.util.List;
import java.util.Random;

public class DiceTrayDialog {

    private final Context context;
    private final Random random = new Random();
    private final List<String> history = new ArrayList<>();
    private String rollMode = "normal";
    private Dialog dialog;
    private TextView logTextView;

    public DiceTrayDialog(Context context) {
        this.context = context;
    }

    public void rollD20WithMod(String label, int mod) {
        int r1 = random.nextInt(20) + 1;
        int r2 = random.nextInt(20) + 1;
        int chosen = r1;
        String detail = String.valueOf(r1);
        if ("adv".equals(rollMode)) {
            chosen = Math.max(r1, r2);
            detail = "max(" + r1 + ", " + r2 + ")";
        } else if ("dis".equals(rollMode)) {
            chosen = Math.min(r1, r2);
            detail = "min(" + r1 + ", " + r2 + ")";
        }
        int total = chosen + mod;
        String crit = chosen == 20 ? "  🎯 CRITIQUE !" : (chosen == 1 ? "  💀 ÉCHEC CRITIQUE" : "");
        String line = "• " + label + " : " + total + " (" + detail + " " + CharacterSheet.formatSigned(mod) + ")" + crit;
        history.add(0, line);
        if (history.size() > 25) {
            history.remove(history.size() - 1);
        }
        show();
    }

    public void quickRoll(int sides) {
        int res = random.nextInt(sides) + 1;
        history.add(0, "• d" + sides + " : " + res);
        if (history.size() > 25) {
            history.remove(history.size() - 1);
        }
        refreshLog();
    }

    public void show() {
        if (dialog != null && dialog.isShowing()) {
            refreshLog();
            return;
        }

        dialog = new Dialog(context);
        dialog.requestWindowFeature(Window.FEATURE_NO_TITLE);

        LinearLayout root = new LinearLayout(context);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(R20UiFactory.dp(context, 14), R20UiFactory.dp(context, 14),
            R20UiFactory.dp(context, 14), R20UiFactory.dp(context, 14));
        root.setBackground(R20UiFactory.roundedBox(context, 0xFF18181B, 0xFF3F3F46, 1, 14));

        LinearLayout header = new LinearLayout(context);
        header.setOrientation(LinearLayout.HORIZONTAL);
        header.setGravity(Gravity.CENTER_VERTICAL);

        TextView title = new TextView(context);
        title.setText("🎲 LANCEUR ROLL20");
        title.setTextColor(0xFFF87171);
        title.setTextSize(13f);
        title.setTypeface(null, Typeface.BOLD);
        header.addView(title, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));

        Button btnClose = R20UiFactory.createPillButton(context, "✕", 0xFF27272A, Color.WHITE, 0xFF3F3F46);
        btnClose.setOnClickListener(v -> dialog.dismiss());
        header.addView(btnClose);
        root.addView(header);

        LinearLayout modeRow = new LinearLayout(context);
        modeRow.setOrientation(LinearLayout.HORIZONTAL);
        modeRow.setPadding(0, R20UiFactory.dp(context, 8), 0, R20UiFactory.dp(context, 8));

        Button bNorm = R20UiFactory.createPillButton(context, "Normal",
            "normal".equals(rollMode) ? R20UiFactory.COLOR_R20_RED : 0xFF27272A, Color.WHITE, 0xFF52525B);
        Button bAdv = R20UiFactory.createPillButton(context, "Av.",
            "adv".equals(rollMode) ? R20UiFactory.COLOR_R20_RED : 0xFF27272A, Color.WHITE, 0xFF52525B);
        Button bDis = R20UiFactory.createPillButton(context, "Désav.",
            "dis".equals(rollMode) ? R20UiFactory.COLOR_R20_RED : 0xFF27272A, Color.WHITE, 0xFF52525B);

        bNorm.setOnClickListener(v -> updateMode("normal", bNorm, bAdv, bDis));
        bAdv.setOnClickListener(v -> updateMode("adv", bNorm, bAdv, bDis));
        bDis.setOnClickListener(v -> updateMode("dis", bNorm, bAdv, bDis));

        LinearLayout.LayoutParams mLp = new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
        mLp.setMargins(R20UiFactory.dp(context, 2), 0, R20UiFactory.dp(context, 2), 0);
        modeRow.addView(bNorm, mLp);
        modeRow.addView(bAdv, mLp);
        modeRow.addView(bDis, mLp);
        root.addView(modeRow);

        GridLayout diceGrid = new GridLayout(context);
        diceGrid.setColumnCount(4);
        int[] sides = {20, 12, 10, 8, 6, 4, 100};
        for (int s : sides) {
            Button db = R20UiFactory.createPillButton(context, "d" + s, 0xFF27272A, Color.WHITE, 0xFF3F3F46);
            db.setOnClickListener(v -> quickRoll(s));
            GridLayout.LayoutParams gLp = new GridLayout.LayoutParams();
            gLp.columnSpec = GridLayout.spec(GridLayout.UNDEFINED, 1f);
            gLp.width = 0;
            gLp.setMargins(R20UiFactory.dp(context, 2), R20UiFactory.dp(context, 2),
                R20UiFactory.dp(context, 2), R20UiFactory.dp(context, 2));
            diceGrid.addView(db, gLp);
        }
        root.addView(diceGrid);

        ScrollView logScroll = new ScrollView(context);
        LinearLayout.LayoutParams scLp = new LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, R20UiFactory.dp(context, 160));
        scLp.topMargin = R20UiFactory.dp(context, 8);

        logTextView = new TextView(context);
        logTextView.setTextColor(0xFFE4E4E7);
        logTextView.setTextSize(12.5f);
        logScroll.addView(logTextView);
        root.addView(logScroll, scLp);

        refreshLog();
        dialog.setContentView(root);
        if (dialog.getWindow() != null) {
            dialog.getWindow().setBackgroundDrawableResource(android.R.color.transparent);
            dialog.getWindow().setLayout(
                (int) (context.getResources().getDisplayMetrics().widthPixels * 0.92),
                ViewGroup.LayoutParams.WRAP_CONTENT
            );
        }
        dialog.show();
    }

    private void updateMode(String mode, Button bNorm, Button bAdv, Button bDis) {
        rollMode = mode;
        bNorm.setBackground(R20UiFactory.roundedBox(context,
            "normal".equals(mode) ? R20UiFactory.COLOR_R20_RED : 0xFF27272A, 0xFF52525B, 1, 8));
        bAdv.setBackground(R20UiFactory.roundedBox(context,
            "adv".equals(mode) ? R20UiFactory.COLOR_R20_RED : 0xFF27272A, 0xFF52525B, 1, 8));
        bDis.setBackground(R20UiFactory.roundedBox(context,
            "dis".equals(mode) ? R20UiFactory.COLOR_R20_RED : 0xFF27272A, 0xFF52525B, 1, 8));
    }

    private void refreshLog() {
        if (logTextView == null) return;
        if (history.isEmpty()) {
            logTextView.setText("Touchez une caractéristique, compétence, sauvegarde ou attaque sur la fiche pour lancer.");
        } else {
            logTextView.setText(String.join("\n\n", history));
        }
    }
}
