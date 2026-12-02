defmodule MicaBff.Blocks do
  @moduledoc """
  Every block the BFF can send and every client can render, part of the spec
  (`MicaBff.Spec`). On the wire a block is `{"type": "section", "props": {...}}`.

  A destination (`to`) is a path (`/pool/1/marketplace`), as ADR 0001 says, or a
  `mailto:` or `tel:` link, which the client hands to the system; an image
  (`image_url`, `logo_url`) is a path or an absolute URL, such as a photo from an
  image catalogue. Paths and images are resolved against the app's base URL. The
  client's router decides what opens a destination (native page, BFF page or web
  page) and how it is presented, except where a section's `present` asks for a sheet.

  A page stays a flat list, and every block on it has an `id` next to its type and
  props. Grouping is the page's markup beside the blocks, a list of regions
  (`MicaBff.Regions`), by those ids.

  `section_begin` and `section_end` are how older apps group: the blocks between
  them, nesting, a group's look cascading as in CSS. A server that sends regions sends
  no markers; they are removed once the minimum app version reads regions. `border`
  and `background` regions replace them (ADR 0001, "Markup").

  A `filter` or `search` narrows down the page it is on by going to that page with
  the filter applied: the server builds the links, with the page's other query
  parameters kept (`/bff/page/marketplace?year=2025&query=sleep`), and the client
  loads the page there in place of the one it shows.
  """
  use MicaBff.Schema, types: MicaBff.Types

  # A status colour: Prism's tag tones. A client shows a tone it doesn't know as neutral.
  @tone {:enum, [:accent, :success, :warning, :danger, :neutral]}

  # Plain text: an optional title and an optional body. With `to` it is tappable:
  # the client shows a chevron and opens `to` on tap. With `count` it is a heading
  # with a number next to the title ("History 3"); `image_url` is an image beside
  # it, such as a pool's logo or an icon.
  #
  # `style` is its look: `plain` text on the page, a `card` (white and raised, such
  # as a link to a panel), `tinted` (on the primary colour's light tint, such as a
  # study to start) or `muted` (on grey, such as a finished study). A muted section
  # has no `to`: the server leaves it out, so whether a section opens anything
  # depends on `to` alone. `present` is how `to` opens when it is a BFF page:
  # `push`ed onto the current page, or in a `sheet` over it. A `mailto:` or `tel:`
  # link goes to the system's mail or phone app.
  defblock :section do
    field(:title, :string)
    field(:body, :string)
    field(:to, :string)
    field(:count, :integer)
    field(:image_url, :string)
    field(:style, {:enum, [:plain, :card, :tinted, :muted]}, fallback: :plain, since: "0.3.0")
    field(:present, {:enum, [:push, :sheet]}, fallback: :push, since: "0.3.0")
  end

  # A picture, such as an illustration. `alt` describes it for a screen reader; a
  # picture without one is decoration. A `hero` fills the width at the top of the
  # page, behind the status bar; an `inline` one sits between the blocks.
  defblock :image do
    field(:image_url, :string, required: true)
    field(:alt, :string)
    field(:placement, {:enum, [:inline, :hero]}, fallback: :inline)
  end

  # The page's title, with `image_url` beside it, such as a panel's logo. A client
  # shows it in its navigation bar.
  defblock :page_title do
    field(:title, :string, required: true)
    field(:image_url, :string)
  end

  # Older apps: opens a group of the blocks up to the matching section_end, replaced
  # by `border` and `background` regions. `background` is a colour token from the
  # design (`grey6`, `primarylight`); `border` draws a line around the group.
  defblock :section_begin do
    field(:background, :string)
    field(:border, :boolean)
  end

  # Older apps: closes the innermost open group.
  defblock :section_end do
  end

  # The one thing the user should do next, highlighted, with a button (`cta`) that
  # opens `to`.
  defblock :next_best_action do
    field(:title, :string, required: true)
    field(:body, :string)
    field(:cta, :string)
    field(:to, :string)
  end

  # One reward total with its status: the label in a tag of `tone`, the amount
  # already formatted by the server ("€ 2,50") and an optional caption under it.
  defblock :reward_amount do
    field(:label, :string, required: true)
    field(:tone, @tone, fallback: :neutral)
    field(:amount, :string, required: true)
    field(:caption, :string)
  end

  # A study in the marketplace: its image, the logo of who runs it, its themes as
  # tags and a line of info ("Duration: 10 min. | Reward: € 2,00"). Opens `to`.
  defblock :advert do
    field(:title, :string, required: true)
    field(:to, :string, required: true)
    field(:image_url, :string)
    field(:logo_url, :string)
    field(:tags, {:list, :string})
    field(:info, :string)
  end

  # A study the user took part in: its status in a tag of `status_tone` and the
  # reward, already formatted ("Reward € 2,50"). Opens `to`.
  defblock :participation do
    field(:title, :string, required: true)
    field(:subtitle, :string)
    field(:status_label, :string)
    field(:status_tone, @tone, fallback: :neutral)
    field(:reward, :string)
    field(:to, :string)
  end

  # Narrows the page down to one of `options`, shown as chips after `label`
  # ("Filter:"). Choosing one goes to its `to`.
  defblock :filter do
    field(:label, :string)
    field(:options, {:list, :filter_option}, required: true)
  end

  # Searches the page: a text field showing `placeholder` when empty and `value`, the
  # text in effect. While the user types, the client goes to `to` with the text as the
  # query parameter `name` after a pause, and to `to` as it is when the field is empty.
  defblock :search do
    field(:name, :string, required: true)
    field(:to, :string, required: true)
    field(:placeholder, :string)
    field(:value, :string)
  end
end
