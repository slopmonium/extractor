Icons from [Lucide](https://lucide.dev) (lucide-static 1.86.0, ISC licence, see
LICENSE-lucide.txt), the icon set Arcane UI uses. Strokes are white and drawn at
32 px so the theme can tint and scale them; add more the same way:

    sed -e 's/stroke="currentColor"/stroke="#ffffff"/' -e 's/width="24"/width="32"/' \
        -e 's/height="24"/height="32"/' -e '/class="lucide/d' <lucide>/icons/NAME.svg > NAME.svg
