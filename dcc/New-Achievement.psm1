function New-Achievement {
    <#
    .SYNOPSIS
        Displays a random Dungeon Crawler Carl achievement.

    .DESCRIPTION
        Selects a random achievement from a CSV file and displays
        it in the console, similar to the Unix fortune command.

        Supports Windows PowerShell 5.1 and PowerShell 7+.
        Consoles without ANSI support fall back to color-only output.

    .PARAMETER Path
        Path to the CSV file containing the achievements.

        The CSV must contain the following column headers:
            Achievement
            Description
            Reward

        Defaults to $HOME\dcc\achievements.csv.

    .PARAMETER Width
        Maximum preferred character width for word wrapping.
        Also determines the width used when centering text.

        Individual words longer than this width are not split.

        Defaults to 50 characters.

    .EXAMPLE
        New-Achievement

        Displays a random achievement using the default settings.

    .EXAMPLE
        New-Achievement -Width 80

        Displays a random achievement using an 80-character width.

    .EXAMPLE
        New-Achievement -Path "C:\Temp\achievements.csv"

        Displays a random achievement from an alternate CSV file.

    .EXAMPLE
        New-Achievement -Path ".\achievements.csv" -Width 60

        Uses a custom CSV file and a 60-character display width.

    .INPUTS
        None. This function does not accept pipeline input.

    .OUTPUTS
        None. Output is written directly to the console.

    .NOTES
        Name:          New-Achievement
        Version:       1.0
        Compatibility: Windows PowerShell 5.1, PowerShell 7+
        Dependencies:  None beyond the achievement CSV file

        Inspired by Dungeon Crawler Carl by Matt Dinniman
        and the Unix fortune command.

        ANSI formatting requires a compatible terminal.

        New achievement! You've documented your code!

        Reward: The next person to maintain it won't hate you.
    #>

    param (
        [string]$Path = "$HOME\dcc\achievements.csv",
        [int]$Width = 50
    )

    # ------------------------------------------------------------
    # Helper Function: Write-Centered
    #
    # Centers text within the configured display width.
    # Headers are magenta, bold, and underlined when supported.
    # Standard centered text is displayed in yellow and bold when supported.
    # ------------------------------------------------------------

    function Write-Centered {
        param (
            [string]$Text,
            [switch]$Header
        )

        # Calculate the number of leading spaces needed to center
        # the text. Prevent negative padding for long strings.
        $padding = [Math]::Max(0, [Math]::Floor(
            ($Width - $Text.Length) / 2
        ))

        # Use the ASCII escape character instead of `e to maintain
        # compatibility with Windows PowerShell 5.1.
        $esc = [char]27

        if ($Header) {

            # Check whether the terminal supports ANSI formatting.
            if ($Host.UI.SupportsVirtualTerminal) {

                # ANSI formatting codes:
                #   1 = Bold
                #   4 = Underline
                #   0 = Reset formatting
                Write-Host (" " * $padding + "${esc}[1;4m${Text}${esc}[0m") -ForegroundColor Magenta
            }
            else {

                # Fall back to color-only formatting for older
                # or otherwise unsupported console hosts.
                Write-Host (" " * $padding + $text) -ForegroundColor Magenta
            }
        }
        else {
            # Check whether the terminal supports ANSI formatting.
            if ($Host.UI.SupportsVirtualTerminal) {

                # ANSI formatting codes:
                #   1 = Bold
                #   4 = Underline
                #   0 = Reset formatting
                Write-Host (" " * $padding + "${esc}[1m${Text}${esc}[0m") -ForegroundColor Yellow
            }
            else {

                # Fall back to color-only formatting for older
                # or otherwise unsupported console hosts.
                Write-Host (" " * $padding + $text) -ForegroundColor Yellow
            }
        }
    }

    # ------------------------------------------------------------
    # Helper Function: Write-Wrapped
    #
    # Wraps text at the configured character width without
    # splitting words or removing existing paragraph breaks.
    # ------------------------------------------------------------

    function Write-Wrapped {
        param ([string]$Text)

        # Process each existing line independently to preserve
        # paragraph breaks. Supports both CRLF and LF line endings.
        foreach ($paragraph in ($Text -split '\r?\n')) {

            # Initialize the current output line.
            $line = ""

            # Split the paragraph into individual words.
            foreach ($word in ($paragraph -split '\s+')) {

                # Ignore empty strings created by whitespace.
                if (!$word) { continue }

                if (!$line) {

                    # Start a new line with the current word.
                    $line = $word
                }
                elseif (($line.Length + $word.Length + 1) -le $Width) {

                    # Append the word if it fits within the
                    # configured width, including the space.
                    $line += " $word"
                }
                else {

                    # The word will not fit. Display the current
                    # line and start a new one.
                    Write-Host $line
                    $line = $word
                }
            }

            # Display the remaining text in the paragraph.
            # Empty paragraphs are retained as blank lines.
            Write-Host $line
        }
    }

    # ------------------------------------------------------------
    # Select Random Achievement
    # ------------------------------------------------------------

    # Import the CSV using UTF-8 encoding to preserve special
    # characters, smart quotes, apostrophes, and punctuation.
    # Select one random achievement from the imported records.
    $row = Import-Csv -Path $Path -Encoding UTF8 | Get-Random

    # ------------------------------------------------------------
    # Display Achievement
    # ------------------------------------------------------------

    # Display the achievement announcement.
    Write-Host ""
    Write-Centered "NEW ACHIEVEMENT!!" -Header
    Write-Host ""

    # Display the centered achievement name.
    Write-Centered $row.Achievement
    Write-Host ""

    # Display the word-wrapped achievement description.
    Write-Wrapped $row.Description
    Write-Host ""

    # Display the reward announcement.
    Write-Centered "REWARD:" -Header
    Write-Host ""

    # Display the word-wrapped reward description.
    Write-Wrapped $row.Reward
    Write-Host ""
}