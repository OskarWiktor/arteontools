import arteontools.ArteonTools;
import arteontools.ArteonToolsException;
import haxe.Json;

/** Compares the output with test vectors written by the Go package. **/
class TestMain {
	static function main() {
		final vectors:Array<Dynamic> = Json.parse(haxe.Resource.getString("vectors"));
		var failed = 0;
		for (v in vectors) {
			final options:WidgetOptions = {
				lang: v.Lang, theme: v.Theme, color: v.Color, corners: v.Corners, text: v.Text,
				border: v.Border, height: v.Height, credit: v.Credit
			};
			var html = "";
			var url = "";
			var threw = false;
			try {
				html = ArteonTools.html(v.Slug, options);
				url = ArteonTools.url(v.Slug, options);
			} catch (error:ArteonToolsException) {
				threw = true;
			}
			if (threw != v.Fails || html != v.HTML || url != v.URL) {
				failed++;
				trace('FAIL ${v.Slug} ${v.Lang}\n got $html\n want ${v.HTML}');
			}
		}
		check(ArteonTools.langs().length == 18, "18 languages");
		check(ArteonTools.tools("en").length > 300, "more than 300 tools in English");
		check(ArteonTools.tools("xx").length == 0, "unknown language gives no tools");
		check(ArteonTools.find("pl", " PX-to-rem ").slug == "px-to-rem", "find cleans the input");
		check(ArteonTools.find("pl", null) == null, "find accepts null");
		check(ArteonTools.html("px-to-rem").indexOf("height:640px") > 0, "options can be left out");
		check(ArteonTools.script() == '<script src="https://arteontools.com/embed.js" defer></script>', "script");
		final summary = '${vectors.length - failed} of ${vectors.length} vectors passed';
		if (failed > 0) throw summary;
		trace(summary);
	}

	static function check(passed:Bool, what:String) {
		if (!passed) throw 'FAIL $what';
	}
}
