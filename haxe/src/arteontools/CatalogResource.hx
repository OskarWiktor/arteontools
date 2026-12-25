package arteontools;

#if macro
import haxe.macro.Context;
import sys.io.File;
#end

/** Compiles the list of tools into the program as a resource. **/
class CatalogResource {
	#if !macro
	public static final NAME:String = embed();
	#end

	static macro function embed() {
		final name = "arteontools-catalog";
		final path = Context.resolvePath("arteontools/catalog.json");
		Context.registerModuleDependency(Context.getLocalModule(), path);
		Context.addResource(name, File.getBytes(path));
		return macro $v{name};
	}
}
