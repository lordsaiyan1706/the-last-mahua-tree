# Colour after Gond art

Asked for by the lead, 28 Dec 2026: Gond colour all over the game, in our own painted style. References: [sheet 1](../art/concepts/direction/gond_sheet_1.webp), [sheet 2](../art/concepts/direction/gond_sheet_2.webp). Nothing is cut from the sheets; everything is drawn by `art/studio/gond.py`. **The lead's own knowledge outranks all of this.**

## What the sources say
| | Source |
|---|---|
| Wall colours: *ramraj* yellow earth, *geru* red, *chui* white, charcoal black, greens from leaves and dung | [Asia News Network](https://asianews.network/mud-walls-to-international-galleries-the-evolution-of-gond-art/), [Mongabay India](https://india.mongabay.com/2024/03/converting-folklores-to-fine-art/), [PARI](https://ruralindiaonline.org/articles/the-visual-storyteller-of-patangarh) |
| Today acrylics on paper and canvas; bright blue, red, yellow | same, and [Deccan Herald](https://www.deccanherald.com/features/emergence-gond-art-2415119) (search summary only) |
| Outline first, then every area filled with fine marks, eyes last; antlers may become a tree | [Google Arts, Dastkari Haat Samiti](https://artsandculture.google.com/exhibit/bwICmTXLbX8iKQ) |
| Traditional motifs had no human figures at first | Asia News Network |
| **Each painter has a signature pattern**, reported to be legally registered | [MeMeraki](https://www.memeraki.com/blogs/posts/signature-patterns-in-gond) |
| Gond painting of Madhya Pradesh has a GI tag since 2023; work by non-Gond people sold as Gond art harms Gond painters | Mongabay India, PARI |

## The rules here
- **Colours:** those earths first, then the blue, teal, orange and rose of the acrylics (`WHITE` ... `ROSE` in gond.py).
- **Marks, only those everyone shares:** dots, dashes, fine lines, chains, triangles, diamonds.
- **Never, because they are somebody's signature:** fish scales, water drops, seeds and grain, half circles inside one another, half moons, striped waves, stars, betel leaves, ropes, nets, plaits, snakes, trishul. The old fish of Chapter 2, the village walls and the moth had scales before; they do not now.
- **From the sheets, left out:** the stick people (that manner is Warli, another people's art), the hunt, the moons, the half circles on stones.
- No deity, no rite, no stated meaning. **[REVIEW]**

## Where it is
| | |
|---|---|
| Bark | bands round the great trunks; a deer, bird or fish on one near trunk in three |
| Earth | rows of colour under the moss, each chapter its own colours (`EARTH`) |
| Logs, platforms, rafts, shelves | bands |
| Chapter 2 | fish on the well's wall |
| Chapter 5 | painted bands and creatures on the ruins: worn now, full in the past |
| The Watcher | leaf veins, fine slanting strokes, dots and dashes in long bands; no scales, no pattern with a meaning ([CHAPTER_5.md](CHAPTER_5.md)) |
| Things | three painted slabs, jars, plants of colour, hanging strings of leaves, flowers and berries |
| Animals | peacock, stag, fawn, langur, tortoise, porcupine, owl, parrot, kingfisher, finch (`game/src/gentle.gd`): they look up when she comes, never block her |

Placed by `Stage.folk()` in `stage.py`: only flat dry ground, away from everything that matters. None where Baghdev is, none on the sky road.

## For the lead
- Before release, work with paid, credited Gond painters, and take advice before the words "Gond art" are used to sell the game (GI tag). **[REVIEW]**
- Whether these mixes and creatures feel right.

## Rows of dots in the earth and the trees (0.76)
Since 0.76 rows of plain dots and short strokes follow the ground and the trunks where light falls on them. Only these two marks are used, in cream, ochre, red earth and leaf green; no figure, no scale, no wave, no seed. They have no stated meaning. They are made by a program after the shape of each thing, and copy no painter's work. **[REVIEW]** by a Gond painter: is it right that earth and trees are filled in this way?
