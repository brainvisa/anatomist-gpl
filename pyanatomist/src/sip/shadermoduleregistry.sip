
namespace anatomist
{

  class ShaderModuleRegistry
  {
%TypeHeaderCode
#include <anatomist/surface/shaderModuleRegistry.h>
%End

  public:
    static bool registerModule( rc_ptr_IShaderModule module,
                                bool replace = false );

    /**
    * \brief Loads the .glsl module files of a directory and of its
    *        sub-directories (see GlslFileModule), and registers them.
    *
    * The \c shaders/modules resource directories (Anatomist and installed
    * plugins) are loaded automatically on first use of the registry; call
    * this for module files stored elsewhere, e.g. in
    * Module::shaderModulesDeclaration(). Files that cannot be read or
    * parsed, and names already registered (unless \p replace), are
    * skipped with a message.
    *
    * \return The number of modules registered.
    */
    static int loadModuleFiles( const std::string & directory,
                                bool replace = false );

    static void removeChangeListener( int id );

    /**
    * \brief Recompiles the shader programs: empties ShaderProgramCache and
    *        refreshes all the windows, which rebuild their programs.
    *
    * Needed when the code of a module changes (reloaded file); not when the
    * modules of an object change (that changes its program key).
    */
    static void invalidatePrograms();

    /**
    * \name Module file watching
    * The directories given to loadModuleFiles() (including the
    * shaders/modules resource directories) are watched while Anatomist
    * runs: a .glsl file added there is loaded, a modified file is reloaded
    * (a file with errors keeps the previous version), a deleted file
    * removes its module. Programs are then recompiled and listeners
    * notified. These two methods are called by the file watcher.
    */
    //@{
    static void rescanModuleFiles();
    static void reloadModuleFile( const std::string & path );
    //@}

    /**
    * \name Shader template watching
    * Every template file read by dynamicShaderBuilder (main.*.glsl,
    * blend.*.glsl, the templates of plugin objects) is watched: when it is
    * modified, the programs are recompiled (invalidatePrograms()). No
    * listener is notified, since the set of modules does not change.
    * watchTemplateFile() is called by the builder, reloadTemplateFile() by
    * the file watcher.
    */
    //@{
    static void watchTemplateFile( const std::string & path );
    static void reloadTemplateFile( const std::string & path );
    //@}

    /**
    * \brief Removes a module.
    * \return True if a module of that name was registered.
    */
    static bool unregisterModule( const std::string & name );

    /// Returns the module of that name, or null if unknown.
    static rc_ptr_IShaderModule module( const std::string & name );

    /// Names of all registered modules, optionally of a single kind.
    static vector_STRING moduleNames();
    static vector_STRING moduleNames( ShaderKind kind );

    /**
    * \brief Returns the module instances matching a set of names.
    *
    * \details
    * Modules are returned in name order. This order does not matter for
    * program generation: dynamicShaderBuilder separates the illumination
    * model from the effects and sorts the effects itself.
    * Unknown names are reported with a warning and skipped.
    *
    * \param names Names of the requested modules.
    * \return The matching module instances.
    */
    // TODO static std::vector<rc_ptr_IShaderModule >
    // resolve( const set_STRING & names );

    /**
    * \brief Tells whether a module can be used on an object.
    *
    * \details
    * Three checks, in this order:
    * 1. the restrictions declared by the module, if any, against
    *    AObject::objectTypeName( obj.type() ): the type must be in
    *    IShaderModule::objectTypes() (\c objects= in a module file) when
    *    it is not empty, and not in IShaderModule::excludedObjectTypes()
    *    (\c exclude=),
    * 2. the templates of the object (GLComponent::glVertexShaderTemplate()
    *    ...) have a place for the module code
    *    (dynamicShaderBuilder::canInject()),
    * 3. a program made of the templates and this module alone compiles
    *    and links (dynamicShaderBuilder::compiles()).
    *
    * Checks 2 and 3 depend only on (module, templates): their result is
    * cached, so each combination is compiled once. The cache is emptied
    * when a module is registered, removed or reloaded, and by
    * invalidatePrograms() (edited templates).
    *
    * Check 3 needs OpenGL: the current context is used, otherwise the
    * shared context of the windows. Without any (no window yet), it is
    * skipped and the result is not cached.
    *
    * An object without GL API is compatible with no module.
    *
    * \param reason Set to the reason of a refusal, if not null.
    */
    static bool isCompatible( const std::string & module, AObject & obj,
                              std::string * reason = nullptr );

    /**
    * \brief Names of the modules of a kind that are compatible with at
    *        least one of the objects (see isCompatible()).
    */
    static vector_STRING
    compatibleModuleNames( ShaderKind kind,
                           const vector_AObjectPtr & objects );

    /**
    * \brief Prints all registered modules (debug).
    */
    static void printModules();
  };

};
