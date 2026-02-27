#import "Basic"; //()(MEMORY_DEBUGGER=true);
#import "String";
Sound :: #import "Sound_Player";

#scope_module

music_base_volume : float = 1;

#scope_file

#scope_module

audio_init :: () {
    success := sound_player_init(.{});
    assert(success);

    Sound.update_history = true;
}

audio_update :: () {
    //
    // Move sound streams forward by dt.
    //
    update(time_delta);

    lock(*Sound.sound_mutex);

    if music_stream {
        music_stream.user_volume_scale = music_base_volume * options_get_music_volume();
    }

    unlock(*Sound.sound_mutex);
}

audio_play_music :: (name: string, volume: float) {
    music = load_audio_file(name);

    if !music.loaded {
        print("Could not load theme music: %\n", name);
        exit(1);
    }

    music_stream = make_stream(*music, .MUSIC);
    set_repeating(music_stream, true);

    if music_stream {
        music_base_volume = volume;
        music_stream.user_volume_scale = music_base_volume * options_get_music_volume();
    }

    start_playing(music_stream);
}

audio_play_sound :: (data: *Sound_Data, perturb: bool = true) {
    if data == null || !data.loaded || options_get_sfx_volume() == 0 {
        return;
    }

    stream := make_stream(data, .GENERAL_SFX);

    if perturb && stream {
        stream.user_volume_scale = random_get_within_range(0.9, 1);
        stream.desired_rate = random_get_within_range(0.9, 1.1);
    }

    stream.user_volume_scale *= options_get_sfx_volume();

    start_playing(stream);
}

#scope_file

music : Sound_Data;
music_stream : *Sound_Stream;
