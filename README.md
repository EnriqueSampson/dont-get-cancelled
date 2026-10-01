# Don't Get Cancelled (prototype)

A throwaway prototype for a single-player roguelike card game set on a deadly game show. You're the network's loyal showrunner. Hurt the contestants for ratings, but keep them alive: a survivor at exactly 1 HP pays ten times the spectacle, and a death pays once and is gone. Hit each episode's viewer target or you're cancelled.

The prototype answers one question: **is landing someone at 1 HP as thrilling as it sounds?**

## Play

```sh
godot --path .        # Godot 4.7.2
```

- Click a card. Single-target cards then need a contestant: each card shows the damage it could do and whether they **COULD DIE**. Right-click or Esc cancels.
- Cards cost airtime (●). **NEXT ROOM** draws two cards and refills airtime. Stars (contestants who survived two episodes) may sabotage your hand or shield each other.
- **WRAP EPISODE** in the last room scores it. Each survivor pays their spectacle (damage taken, with bonuses) times their close-call multiplier: ×10 at 1 HP, ×5 at 15% or less, ×3 at 30%, ×1.5 at 50%, otherwise ×1. A death pays ×1.5 once.
- Between episodes: spend the budget on cards and sponsors. Five episodes make a season.

## Tests and tuning

```sh
godot --headless --path . --script res://tests/run_tests.gd    # rule checks
godot --headless --path . --script res://tests/balance_sim.gd  # a cautious bot plays 200 seasons
```

Every number lives in `scripts/game/content.gd`.
