/* Engine<->game ABI probes: offsets/sizes of everything the engine and a game share in memory.
   Compiled once against the engine's headers and once against the game's; the outputs must match. */
#include <stdio.h>
#include <stddef.h>
#define O(T,f) printf("%-16s %-22s %5zu\n", #T, #f, offsetof(T, f));
#define S(T)   printf("%-16s %-22s %5zu\n", #T, "sizeof", sizeof(T));
static void probes(void) {
    S(entity_state_t) O(entity_state_t,number) O(entity_state_t,origin) O(entity_state_t,effects)
    O(entity_state_t,renderfx) O(entity_state_t,solid) O(entity_state_t,sound) O(entity_state_t,event)
    S(pmove_state_t) O(pmove_state_t,origin) O(pmove_state_t,pm_flags) O(pmove_state_t,delta_angles)
    S(player_state_t) O(player_state_t,viewangles) O(player_state_t,gunindex) O(player_state_t,blend)
    O(player_state_t,fov) O(player_state_t,rdflags) O(player_state_t,stats)
    S(usercmd_t) S(cplane_t) S(trace_t) S(pmove_t) O(pmove_t,s) O(pmove_t,cmd) O(pmove_t,touchents)
    O(pmove_t,viewangles) O(pmove_t,groundentity) O(pmove_t,trace) O(pmove_t,pointcontents)
    O(edict_t,s) O(edict_t,client) O(edict_t,inuse) O(edict_t,linkcount) O(edict_t,area)
    O(edict_t,num_clusters) O(edict_t,clusternums) O(edict_t,headnode) O(edict_t,areanum)
    O(edict_t,svflags) O(edict_t,mins) O(edict_t,absmin) O(edict_t,size) O(edict_t,solid)
    O(edict_t,clipmask) O(edict_t,owner)
    O(gclient_t,ps) O(gclient_t,ping)
    O(game_import_t,bprintf) O(game_import_t,sound) O(game_import_t,configstring) O(game_import_t,modelindex)
    O(game_import_t,setmodel) O(game_import_t,trace) O(game_import_t,linkentity) O(game_import_t,BoxEdicts)
    O(game_import_t,Pmove) O(game_import_t,multicast) O(game_import_t,WriteChar) O(game_import_t,TagMalloc)
    O(game_import_t,cvar) O(game_import_t,argc) O(game_import_t,AddCommandString) O(game_import_t,DebugGraph)
    O(game_export_t,apiversion) O(game_export_t,Init) O(game_export_t,SpawnEntities) O(game_export_t,ClientConnect)
    O(game_export_t,RunFrame) O(game_export_t,ServerCommand) O(game_export_t,edicts) O(game_export_t,edict_size)
    O(game_export_t,num_edicts) O(game_export_t,max_edicts) S(game_export_t)
}
int main(void) { probes(); return 0; }
