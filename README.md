<p align="center">
  <img src="icon.png" width="112" alt="Smart Package Tracker workflow icon">
</p>

# Smart Package Tracker for Alfred

Track a package straight from Alfred. Type `tk` and your tracking number, choose a carrier, and press Return to open its tracking page in your default browser. When a number fits multiple carriers, Alfred shows the candidates with their logos. 17TRACK is always available as a fallback.

**[Download SmartTracker.alfredworkflow](SmartTracker.alfredworkflow?raw=true)**

## Install

1. Install Alfred 5 or 6 with the [Powerpack](https://www.alfredapp.com/powerpack/).
2. Double-click the downloaded `SmartTracker.alfredworkflow` file.
3. Confirm the import in Alfred.

SmartTracker runs with the Zsh included in macOS.

### Update an installed copy

Double-click the new `.alfredworkflow` file and confirm the import. Alfred matches the installed workflow by its bundle ID, `me.tianshilei.smarttracker`. If you installed an older copy with `com.local.smarttracker`, change its Bundle ID once in the workflow details in Alfred Preferences before importing the update. [Alfred's workflow sharing guide](https://www.alfredapp.com/help/workflows/advanced/sharing-workflows/)

## Usage

| Type in Alfred | What you’ll see |
| --- | --- |
| `tk 1Z9999999999999999` | UPS and 17TRACK |
| `tk 9400 0000 0000 0000 0000 00` | USPS, FedEx, and 17TRACK |
| `tk 44444444444444` | FedEx, DHL eCommerce, and 17TRACK |
| `tk ups <number>` | The UPS result for a UPS or Mail Innovations number |
| `tk fedexscan <barcode>` | The tracking ID extracted from a 32-character ASTRA or 34-digit FDX1D barcode |
| `tk fic <number>` | The FedEx International Connect tracker |

Use `tk <carrier> <number>` to select a carrier directly. The available names are `ups`, `usps`, `fedex`, `dhl`, `amazon`, and `ontrac`. The `ups` option also accepts a USPS Delivery Confirmation number shared with UPS Mail Innovations.

Paste one number at a time. The filter removes spaces and dashes, uppercases letters, and accepts tracking IDs of 5–50 letters or digits. Matching runs locally as you type. Pressing Return sends the number to the site you select, which supplies the shipment status.

## Supported carriers

| Carrier | Formats and routing |
| --- | --- |
| **UPS** | `1Z` plus 16 letters or digits, `T` plus 10 digits, and 9- or 12-digit numbers, including UPS Delivery Notices. Mail Innovations IDs use `MI` plus a six-digit account and up to 22 letters or digits, or an 18-digit sequence number. [UPS tracking formats](https://www.ups.com/us/en/support/tracking-support) |
| **USPS** | Domestic package IDs, Intelligent Mail package barcode scans, Certified Mail receipts, Redelivery notices, and international postal IDs. See [USPS barcode details](#usps-barcode-details). |
| **FedEx** | 12-, 14-, 15-, 20-, and 22-digit candidates, `DT` followed by 12 digits for door tags, and 34-digit `96` barcodes with 12- or 14-digit tracking IDs. [FedEx tracking number guide](https://www.fedex.com/us/developer/downloads/pdf/2025/FedEx_Ship_Manager_Server_20.09_Developer_Guide.pdf#page=1183) · [Barcode fields](https://developer.fedex.com/api/en-us/catalog/open-ship/docs.html) · [Door tags](https://www.fedex.com/en-us/delivery-manager/door-tag.html) |
| **DHL** | 10-digit Express waybills and short `JJD` IDs. Longer `JD` and `JJD` piece IDs, including `(J) JD…`, use the general DHL tracker. eCommerce candidates include `GM`, `3S`, `JVGL`, `VGL`, 14-, 16-, and 25-digit IDs, and `RX` plus nine digits and `DE`. Use `tk dhl <number>` when you know DHL handles a shared format or a merchant-assigned ID. [DHL examples](https://www.dhl.com/cz-en/home/tracking.html) · [eCommerce formats](https://areaclientes.dhl.es/selfservice/Information?Language=EN) · [Americas tracking guide](https://developer.dhl.com/api-reference/tracking-dhl-ecommerce-americas?lang=th&language_content_entity=en) |
| **Amazon Shipping** | `TBA` IDs use the U.S. tracker. `UK` and legacy `A1` plus 10 digits use the UK tracker. `FR`, `IT`, and `ES` plus 10 digits suggest the matching regional tracker. Amazon retail orders may also have details in **Your Orders**. [Amazon Shipping](https://shipping.amazon.com/tracking) · [UK format](https://developer-docs.shipping.amazon.com/apis/changelog/pre-launch-announcement-amazon-shipping-tracking-id-format-update-for-uk) · [European tracking](https://developer-docs.shipping.amazon.com/apis/lang-zh_CN/changelog/launch-announcement-carrierid-standardization-for-cross-border-shipments-frites) |
| **OnTrac** | `C` and `D` with a numeric suffix, and `1LS`, `LS`, `LX`, and `BN` with an alphanumeric suffix. For foreign postal formats that share the `LS` or `LX` prefix, a valid S10 check digit gives the postal match priority. [OnTrac tracking guidance](https://www.ontrac.com/support/) · [UPU S10 standard](https://www.upu.int/UPU/media/upu/files/postalSolutions/programmesAndServices/standards/S10-12.pdf) |
| **17TRACK** | Searches for the carrier when the number is ambiguous or unfamiliar. [How 17TRACK works](https://help.17track.net/hc/en-us/articles/235562267-How-does-17TRACK-work) |

### USPS barcode details

- **Domestic IDs.** The filter recognizes 22-digit IDs starting with `92`–`95`, 26-digit IDs starting with `92`–`94`, legacy `91` IDs of 16–22 digits, and other 20–21 digit `92`–`95` matches. It also recognizes 20-digit `70` Certified Mail receipts. [Publication 199](https://postalpro.usps.com/mnt/glusterfs/2026-07/Pub%20199_v35_07022026.pdf#page=451) · [Certified Mail receipt](https://pe.usps.com/archive/pdf/dmmarchive20100607/503.pdf#page=10)
- **Full barcodes.** The filter strips the ZIP or ZIP+4 from supported 30- and 34-digit scans starting with `420` and reads GS1 separators when present. If a 34-digit scan fits two layouts, the USPS check digit can resolve the match. If both layouts remain possible, Alfred shows both extracted numbers and 17TRACK uses the first. [Postal barcode standards](https://pe.usps.com/text/dmm300/204.htm) · [Check digit calculation](https://postalpro.usps.com/mnt/glusterfs/2026-07/Pub%20199_v35_07022026.pdf#page=58)
- **Redelivery and legacy international IDs.** A 16-digit USPS Redelivery notice can overlap with DHL eCommerce. A legacy 10-digit `82` Global Express Guaranteed number can overlap with DHL Express. Alfred offers both candidates. [Redelivery guidance](https://faq.usps.com/articles/FAQ/How-to-find-your-tracking-number) · [Global Express Guaranteed](https://about.usps.com/postal-bulletin/2007/html/pb22218/kit1_006.html)
- **International IDs.** A 13-character S10 number ending in `US` goes to USPS. For supported foreign-issued IDs with a valid check digit, Alfred offers USPS as a candidate for the U.S. delivery leg. Tracking events depend on the mail service and which carrier handles delivery. [USPS international examples](https://faq.usps.com/articles/FAQ/International-Inquiries-The-Basics)

## Develop and build

The `tk` [Script Filter](https://www.alfredapp.com/help/workflows/inputs/script-filter/) runs [`tracker.zsh`](tracker.zsh) with the query as an argument. The filter returns [Alfred JSON](https://www.alfredapp.com/help/workflows/inputs/script-filter/json/) with a tracking URL for each result. The selected URL goes straight to Alfred’s [Open URL action](https://www.alfredapp.com/help/workflows/actions/open-url/).

From the repository root, run the filter with a sample number and validate [`info.plist`](info.plist).

```sh
/bin/zsh -f ./tracker.zsh '9400 0000 0000 0000 0000 00'
/usr/bin/plutil -lint info.plist
```

For a new release, bump the workflow version in `info.plist`, keep the bundle ID `me.tianshilei.smarttracker`, and rebuild the archive.

```sh
/usr/bin/zip -X -FS SmartTracker.alfredworkflow info.plist tracker.zsh icon.png icons/*.png README.md
/usr/bin/unzip -t SmartTracker.alfredworkflow
```

## Contributing

[Open an issue](https://github.com/shiltian/smarttracker-alfred/issues) if a tracking format is missing or a carrier link changes. Include the carrier, an example format, and the result Alfred showed. For a patch, keep carrier matching and its URL in `tracker.zsh` and update the coverage table.

## Credits

The workflow uses published carrier marks to identify tracking results. [UPS](https://www.ups.com/assets/resources/webcontent/images/ups-logo.svg) · [USPS](https://www.usps.com/global-elements/images/logo_mobile.svg) · [FedEx](https://www.fedex.com/content/dam/fedex-com/logos/FedEx-Logo.png) · [DHL](https://www.dhl.de/.resources/dhl/webresources/assets/img/dhl-official.svg) · [Amazon Shipping](https://m.media-amazon.com/images/G/01/shippercentral/favicon._V534724668_.ico) · [OnTrac](https://www.ontrac.com/wp-content/themes/ontrac/assets/images/logo-symbol.svg) · [17TRACK](https://res.17track.net/global-v2/imgs/oauth_image/apple_touch_152x152.png)
