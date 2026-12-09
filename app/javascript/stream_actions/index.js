import { StreamActions } from "@hotwired/turbo"

import close from "./close"
import appendToOpener from "./append_to_opener"
StreamActions.close = close
StreamActions.appendToOpener = appendToOpener
