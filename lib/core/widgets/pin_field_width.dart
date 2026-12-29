/// Width of each box so that [count] PIN boxes always fit in [available].
double pinFieldWidth(double available, {int count = 6}) =>
    ((available - (count - 1) * 8) / count).clamp(28.0, 48.0);
